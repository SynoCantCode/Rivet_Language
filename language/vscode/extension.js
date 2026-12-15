// hover over a RISC-V word in a .s file to see what it means
// hover, go to definition and call hierarchy for Rivet (.riv) files
const vscode = require("vscode");
const path = require("path");
const { instructions, registers, directives } = require("./riscv_words");
const rivet = require("./rivet_index");
const textureViewer = require("./texture_viewer");
const modelViewer = require("./model_viewer");

// the project folder is the one that holds language/ and programs/
function findRoot(fsPath) {
    let dir = path.dirname(fsPath);
    while (true) {
        if (require("fs").existsSync(path.join(dir, "language", "run.sh"))) return dir;
        const up = path.dirname(dir);
        if (up === dir) break;
        dir = up;
    }
    const folder = vscode.workspace.workspaceFolders && vscode.workspace.workspaceFolders[0];
    return folder ? folder.uri.fsPath : path.dirname(fsPath);
}

// one index per project, thrown away when a .riv or .s file changes, built again on the next use
const indexes = new Map();
function getIndex(document) {
    const root = findRoot(document.uri.fsPath);
    if (!indexes.has(root)) indexes.set(root, rivet.build(root));
    return indexes.get(root);
}

// the whole word under the cursor, like game.leave or Syscall::Sleep
const TOKEN = /[A-Za-z_]\w*(?:(?:\.|::)[A-Za-z_]\w*)*/;

function defAtCursor(document, position) {
    const range = document.getWordRangeAtPosition(position, TOKEN);
    if (!range) return null;
    const index = getIndex(document);
    const def = rivet.resolveToken(index, document.getText(range), document.uri.fsPath);
    return def ? { def, range, index } : null;
}

// where a definition is, as a vscode location
function nameRange(def) {
    const col = rivet.nameColumn(def);
    return new vscode.Range(def.line, col, def.line, col + def.name.length);
}
function locationOf(def) {
    const line = def.member ? def.member.line : def.line;
    return new vscode.Location(vscode.Uri.file(def.file.abs), new vscode.Position(line, 0));
}

const hoverProvider = {
    provideHover(document, position) {
        const hit = defAtCursor(document, position);
        if (!hit) return null;
        const text = new vscode.MarkdownString(rivet.hoverMarkdown(hit.index, hit.def));
        return new vscode.Hover(text, hit.range);
    },
};

const definitionProvider = {
    provideDefinition(document, position) {
        const hit = defAtCursor(document, position);
        return hit ? locationOf(hit.def) : null;
    },
};

// the call the cursor is inside: the function name and which input we are on
function callAt(line, column) {
    // hide the insides of strings and drop comments so their brackets and commas do not count
    const code = line.slice(0, column).replace(/"[^"]*"?/g, "_").replace(/\/\/.*$/, "");
    let depth = 0;
    let which = 0;
    for (let i = code.length - 1; i >= 0; i--) {
        const c = code[i];
        if (c === ")" || c === "]") {
            depth++;
        } else if (c === "[") {
            depth--;
        } else if (c === "(") {
            if (depth > 0) {
                depth--;
                continue;
            }
            const m = /([A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*)\s*$/.exec(code.slice(0, i));
            // a bracket with no name in front is only grouping so keep looking
            if (m) return { name: m[1], which };
            which = 0;
        } else if (c === "," && depth === 0) {
            which++;
        }
    }
    return null;
}

// where each input sits inside the function's first line
function inputsOf(text) {
    const open = text.indexOf("(");
    const close = text.lastIndexOf(")");
    const inputs = [];
    if (open < 0 || close < 0) return inputs;
    let at = open + 1;
    for (const part of text.slice(open + 1, close).split(",")) {
        const word = part.trim();
        if (word) {
            const start = text.indexOf(word, at);
            inputs.push({ start, end: start + word.length, name: word.split(/\s+/).pop() });
        }
        at += part.length + 1;
    }
    return inputs;
}

// the pop up while you type a call: every input in order with its description
const signatureProvider = {
    provideSignatureHelp(document, position) {
        const call = callAt(document.lineAt(position.line).text, position.character);
        if (!call) return null;
        const index = getIndex(document);
        const def = rivet.resolveToken(index, call.name, document.uri.fsPath);
        if (!def || def.kind !== "fn") return null;

        const inputs = inputsOf(def.text);
        // the note has one line per input like  - kind: the slot
        const note = rivet.noteFor(index.root, def);
        const list = inputs.map((input, i) => {
            const found = new RegExp("^- " + input.name + ":(.*)$", "m").exec(note);
            const name = i === call.which ? "**" + input.name + "**" : input.name;
            return "- " + name + (found ? ": " + found[1].trim() : "");
        });

        const about = [list.join("\n"), def.comments.join("  \n")].filter(Boolean).join("\n\n");
        const signature = new vscode.SignatureInformation(def.text, new vscode.MarkdownString(about));
        signature.parameters = inputs.map((input) => new vscode.ParameterInformation([input.start, input.end]));

        const help = new vscode.SignatureHelp();
        help.signatures = [signature];
        help.activeSignature = 0;
        help.activeParameter = call.which;
        return help;
    },
};

// a call hierarchy entry for a Rivet function
function itemForDef(def) {
    const range = new vscode.Range(def.line, 0, def.endLine, 0);
    return new vscode.CallHierarchyItem(vscode.SymbolKind.Function, rivet.displayName(def), def.file.rel, vscode.Uri.file(def.file.abs), range, nameRange(def));
}

// a call hierarchy entry for an asm label (only the callers are followed from here)
function itemForLabel(file, label) {
    const range = new vscode.Range(label.line, 0, label.line, 0);
    return new vscode.CallHierarchyItem(vscode.SymbolKind.Function, label.name, file.rel, vscode.Uri.file(file.abs), range, range);
}

// the Rivet function an item points at
function defOfItem(index, item) {
    const def = rivet.defAtLine(index, item.uri.fsPath, item.selectionRange.start.line);
    return def && def.kind === "fn" ? def : null;
}

const callHierarchyProvider = {
    prepareCallHierarchy(document, position) {
        const hit = defAtCursor(document, position);
        if (!hit || hit.def.kind !== "fn") return null;
        return itemForDef(hit.def);
    },

    provideCallHierarchyIncomingCalls(item) {
        const index = indexes.get(findRoot(item.uri.fsPath)) || rivet.build(findRoot(item.uri.fsPath));
        const def = defOfItem(index, item);
        if (!def) return [];
        // group the call sites by the function (or asm label) they sit in
        const groups = new Map();
        for (const c of rivet.callersOf(index, def)) {
            const owner = c.file.kind === "riv" ? c.fn : c.label;
            const key = c.file.abs + ":" + (owner ? owner.line : "top");
            if (!groups.has(key)) {
                let from = null;
                if (c.file.kind === "riv" && c.fn) from = itemForDef(c.fn);
                else if (c.file.kind === "asm" && c.label) from = itemForLabel(c.file, c.label);
                if (!from) continue;
                groups.set(key, { from, ranges: [] });
            }
            groups.get(key).ranges.push(new vscode.Range(c.line, c.col, c.line, c.col + c.length));
        }
        return [...groups.values()].map((g) => new vscode.CallHierarchyIncomingCall(g.from, g.ranges));
    },

    provideCallHierarchyOutgoingCalls(item) {
        const index = indexes.get(findRoot(item.uri.fsPath)) || rivet.build(findRoot(item.uri.fsPath));
        const def = defOfItem(index, item);
        if (!def) return [];
        // group the calls by the function they go to
        const groups = new Map();
        for (const o of rivet.outgoingOf(index, def)) {
            const key = o.def.file.abs + ":" + o.def.line;
            if (!groups.has(key)) groups.set(key, { to: itemForDef(o.def), ranges: [] });
            groups.get(key).ranges.push(new vscode.Range(o.line, o.col, o.line, o.col + o.length));
        }
        return [...groups.values()].map((g) => new vscode.CallHierarchyOutgoingCall(g.to, g.ranges));
    },
};

function activate(context) {
    textureViewer.register(context);
    modelViewer.register(context);
    const provider = {
        provideHover(document, position) {
            // a word is letters, numbers and dots like fadd.s or .globl
            const range = document.getWordRangeAtPosition(position, /\.?[A-Za-z_][A-Za-z0-9_.]*/);
            if (!range) {
                return null;
            }
            let word = document.getText(range).toLowerCase();

            // nothing to show inside a comment
            const before = document.lineAt(position.line).text.slice(0, range.start.character);
            if (before.includes("#")) {
                return null;
            }

            const text = new vscode.MarkdownString();
            if (directives[word]) {
                text.appendCodeblock(word, "asm");
                text.appendText(directives[word]);
                return new vscode.Hover(text, range);
            }
            if (registers[word]) {
                text.appendCodeblock(word + "  (" + registers[word][0] + ")", "asm");
                text.appendText(registers[word][1]);
                return new vscode.Hover(text, range);
            }
            if (instructions[word]) {
                text.appendCodeblock(instructions[word][0], "asm");
                text.appendText(instructions[word][1]);
                return new vscode.Hover(text, range);
            }
            return null;
        },
    };

    // every .s and .S file, whatever language VS Code thinks it is
    const files = [{ pattern: "**/*.s" }, { pattern: "**/*.S" }];
    context.subscriptions.push(vscode.languages.registerHoverProvider(files, provider));

    // Rivet files
    const rivFiles = { language: "rivet" };
    context.subscriptions.push(vscode.languages.registerHoverProvider(rivFiles, hoverProvider));
    context.subscriptions.push(vscode.languages.registerSignatureHelpProvider(rivFiles, signatureProvider, "(", ","));
    context.subscriptions.push(vscode.languages.registerDefinitionProvider(rivFiles, definitionProvider));
    context.subscriptions.push(vscode.languages.registerCallHierarchyProvider(rivFiles, callHierarchyProvider));

    // forget the index when a .riv or .s file is made, changed or deleted
    const watcher = vscode.workspace.createFileSystemWatcher("**/*.{riv,s,S}");
    const forget = () => indexes.clear();
    watcher.onDidChange(forget);
    watcher.onDidCreate(forget);
    watcher.onDidDelete(forget);
    context.subscriptions.push(watcher);
}

function deactivate() {}

module.exports = { activate, deactivate };
