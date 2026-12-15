// finds Rivet definitions and calls in the project's .riv and .s files
// plain node, no vscode in here, so a test can use it directly
const fs = require("fs");
const path = require("path");

// folders we never look in, they are big or hold built files
const SKIP_DIRS = new Set(["node_modules", "build", "hardware", ".git", ".claude", ".vscode"]);

// words that look like calls but are not
const NOT_CALLS = new Set(["if", "elif", "while", "for", "return", "as", "sizeof", "and", "or", "not", "AND", "OR", "NOT", "XOR"]);

// one spelling for a path, so C:/a and c:\A match
function norm(p) {
    return path.normalize(p).toLowerCase();
}

// lower number = looked at first when two files have the same name
function rank(rel) {
    if (rel.startsWith("language/libraries")) return 0;
    if (rel.startsWith("language/runtime")) return 1;
    if (rel.startsWith("programs/os")) return 2;
    if (rel.startsWith("docs/notes/tests")) return 9;
    return 3;
}

// walk the folder and give back every .riv and .s file
function listFiles(root) {
    const found = [];
    function walk(dir) {
        let entries;
        try {
            entries = fs.readdirSync(dir, { withFileTypes: true });
        } catch (e) {
            return;
        }
        for (const entry of entries) {
            const full = path.join(dir, entry.name);
            if (entry.isDirectory()) {
                if (!SKIP_DIRS.has(entry.name)) walk(full);
            } else if (/\.riv$/i.test(entry.name)) {
                found.push(full);
            } else if (/\.s$/i.test(entry.name)) {
                // a .s next to a .riv of the same name is the compiler's output, not ours
                if (!fs.existsSync(full.replace(/\.s$/i, ".riv"))) found.push(full);
            }
        }
    }
    walk(root);
    return found;
}

// blank out the strings and cut the // comment, columns stay the same
function codeOnly(line) {
    let out = line.replace(/"(?:[^"\\]|\\.)*"/g, (s) => " ".repeat(s.length));
    const cut = out.indexOf("//");
    if (cut >= 0) out = out.slice(0, cut);
    return out;
}

// the // lines directly above a line, no blank line between
function commentsAbove(lines, index) {
    const found = [];
    let i = index - 1;
    while (i >= 0 && /^\s*\/\//.test(lines[i])) {
        found.unshift(lines[i].replace(/^\s*\/\/ ?/, "").trim());
        i--;
    }
    return found;
}

// read one .riv file and list what it defines
function parseRiv(abs, rel) {
    const lines = fs.readFileSync(abs, "utf8").split(/\r?\n/);
    const module = path.basename(abs).replace(/\.riv$/i, "");
    const file = { abs, rel, module, lines, defs: [], fns: [], isMain: false, kind: "riv" };
    let openFn = null;
    let openEnum = null;

    for (let i = 0; i < lines.length; i++) {
        const text = lines[i];
        let m;

        if (openFn) {
            if (/^endfn\b/.test(text)) {
                openFn.endLine = i;
                openFn = null;
            }
            continue;
        }
        if (openEnum) {
            if (/^endenum\b/.test(text)) {
                openEnum = null;
            } else if ((m = /^\s+(\w+)/.exec(text)) && !/^\s*\/\//.test(text)) {
                openEnum.members.push({ name: m[1], line: i, comments: commentsAbove(lines, i), value: openEnum.members.length });
            }
            continue;
        }

        if ((m = /^(extern\s+)?fn\s+[^()]*?(\w+)\s*\(/.exec(text))) {
            const def = { kind: "fn", name: m[2], extern: !!m[1], file, line: i, endLine: i, text: text.trim(), comments: commentsAbove(lines, i) };
            file.defs.push(def);
            file.fns.push(def);
            if (!def.extern) openFn = def;
            if (def.name === "main") file.isMain = true;
        } else if ((m = /^const\s+(.+?)\s+(\w+)\s*=\s*(.+?)\s*$/.exec(text))) {
            file.defs.push({ kind: "const", name: m[2], valueText: m[3], file, line: i, text: text.trim(), comments: commentsAbove(lines, i) });
        } else if ((m = /^enum\s+(\w+)/.exec(text))) {
            openEnum = { kind: "enum", name: m[1], members: [], file, line: i, text: text.trim(), comments: commentsAbove(lines, i) };
            file.defs.push(openEnum);
        } else if ((m = /^(?!include\b|fn\b|extern\b|const\b|enum\b|end|if\b|while\b|for\b)([A-Za-z_][\w ]*?[\^*]*)\s+(\w+)(\[[^\]]*\])?\s*(=.*)?$/.exec(text))) {
            file.defs.push({ kind: "global", name: m[2], file, line: i, text: text.trim(), comments: commentsAbove(lines, i) });
        }
    }
    return file;
}

// read one .s file and list its labels
function parseAsm(abs, rel) {
    const lines = fs.readFileSync(abs, "utf8").split(/\r?\n/);
    const file = { abs, rel, module: path.basename(abs).replace(/\.s$/i, ""), lines, labels: [], kind: "asm" };
    for (let i = 0; i < lines.length; i++) {
        const m = /^([A-Za-z_.][\w.]*):/.exec(lines[i]);
        if (m && !m[1].startsWith(".")) file.labels.push({ name: m[1], line: i });
    }
    return file;
}

// read the whole project once
function build(root) {
    const index = { root, rivFiles: [], asmFiles: [], byKey: new Map(), byFile: new Map() };
    for (const abs of listFiles(root)) {
        const rel = path.relative(root, abs).split(path.sep).join("/");
        let file;
        try {
            file = /\.riv$/i.test(abs) ? parseRiv(abs, rel) : parseAsm(abs, rel);
        } catch (e) {
            continue;
        }
        index.byFile.set(norm(abs), file);
        if (file.kind === "asm") {
            index.asmFiles.push(file);
            continue;
        }
        index.rivFiles.push(file);
        for (const def of file.defs) {
            const key = file.module + "." + def.name;
            if (!index.byKey.has(key)) index.byKey.set(key, []);
            index.byKey.get(key).push(def);
        }
    }
    for (const list of index.byKey.values()) {
        list.sort((a, b) => rank(a.file.rel) - rank(b.file.rel));
    }
    return index;
}

// the name a def is called by from other files: file.name, or just name in the main file
function displayName(def) {
    return def.file.isMain ? def.name : def.file.module + "." + def.name;
}

// find the definition for a word like game.leave, handle_trap or Syscall::Sleep
// fromAbs is the file the word is in, bare names are looked up there
function resolveToken(index, token, fromAbs) {
    const parts = token.split("::");
    const left = parts[0].split(".");
    const member = parts[1];
    const wantKind = member ? "enum" : null;

    let candidates = [];
    if (left.length >= 2) {
        candidates = index.byKey.get(left[0] + "." + left[1]) || [];
    } else {
        const own = index.byFile.get(norm(fromAbs || ""));
        if (own && own.kind === "riv") candidates = own.defs.filter((d) => d.name === left[0]);
    }
    let def = candidates.find((d) => !wantKind || d.kind === wantKind);
    if (!def) return null;
    if (member && def.kind === "enum") {
        const found = def.members.find((x) => x.name === member);
        if (!found) return def;
        return Object.assign({}, def, { member: found });
    }
    return def;
}

// which def is on this line of this file (used when the cursor is on a definition)
function defAtLine(index, abs, line) {
    const file = index.byFile.get(norm(abs));
    if (!file || file.kind !== "riv") return null;
    return file.defs.find((d) => d.line === line) || null;
}

// the function a line is inside
function fnAtLine(file, line) {
    return file.fns.find((f) => line >= f.line && line <= f.endLine) || null;
}

// where a def's name sits on its definition line
function nameColumn(def) {
    const line = def.file.lines[def.line];
    const col = line.search(new RegExp("\\b" + def.name + "\\b"));
    return col < 0 ? 0 : col;
}

// every place a function is called: { file, line, col, length, fn, label }
// fn is the Rivet function around the call, label is the asm label around it
function callersOf(index, def) {
    const calls = [];
    const full = def.file.module + "." + def.name;
    const asmKey = def.file.isMain ? def.name : full;
    const prefixed = new RegExp("(?<![\\w.])" + full.replace(/\./g, "\\.") + "\\s*\\(", "g");
    const bare = new RegExp("(?<![\\w.:])" + def.name + "\\s*\\(", "g");

    for (const file of index.rivFiles) {
        const sameFile = file === def.file;
        for (let i = 0; i < file.lines.length; i++) {
            if (sameFile && i === def.line) continue;
            const code = codeOnly(file.lines[i]);
            if (!code.includes(def.name)) continue;
            const patterns = sameFile ? [prefixed, bare] : def.file.isMain ? [] : [prefixed];
            const seen = new Set();
            for (const pattern of patterns) {
                pattern.lastIndex = 0;
                let m;
                while ((m = pattern.exec(code))) {
                    const col = m.index;
                    if (seen.has(col) || (pattern === bare && seen.has(col - 0))) continue;
                    seen.add(col);
                    calls.push({ file, line: i, col, length: m[0].replace(/\s*\($/, "").length, fn: fnAtLine(file, i) });
                }
            }
        }
    }

    const asmPattern = new RegExp("\\b(?:call|jal|j|tail)\\s+(?:[a-z0-9]+\\s*,\\s*)?" + asmKey.replace(/\./g, "\\.") + "(?![\\w.])");
    for (const file of index.asmFiles) {
        for (let i = 0; i < file.lines.length; i++) {
            const text = file.lines[i].split("#")[0];
            const m = asmPattern.exec(text);
            if (!m) continue;
            let label = null;
            for (const l of file.labels) {
                if (l.line <= i) label = l;
            }
            const col = text.lastIndexOf(asmKey);
            calls.push({ file, line: i, col, length: asmKey.length, label });
        }
    }
    return calls;
}

// the calls inside a function body: { def, line, col, length }
function outgoingOf(index, def) {
    const out = [];
    if (def.kind !== "fn" || def.extern) return out;
    const file = def.file;
    for (let i = def.line + 1; i < def.endLine; i++) {
        const code = codeOnly(file.lines[i]);
        const prefixed = /(?<![\w.])([A-Za-z_]\w*)\.([A-Za-z_]\w*)\s*\(/g;
        const bare = /(?<![\w.:])([A-Za-z_]\w*)\s*\(/g;
        let m;
        while ((m = prefixed.exec(code))) {
            const target = (index.byKey.get(m[1] + "." + m[2]) || []).find((d) => d.kind === "fn");
            if (target) out.push({ def: target, line: i, col: m.index, length: m[1].length + 1 + m[2].length });
        }
        while ((m = bare.exec(code))) {
            if (NOT_CALLS.has(m[1])) continue;
            const target = file.fns.find((d) => d.name === m[1]);
            if (target) out.push({ def: target, line: i, col: m.index, length: m[1].length });
        }
    }
    return out;
}

// the # comment block above a label in an asm file
function asmComment(index, module, label) {
    const candidates = index.asmFiles.filter((f) => f.module === module);
    candidates.sort((a, b) => rank(a.rel) - rank(b.rel));
    for (const file of candidates) {
        const found = file.labels.find((l) => l.name === label);
        if (!found) continue;
        let i = found.line - 1;
        while (i >= 0 && file.lines[i].trim() === "") i--;
        const block = [];
        while (i >= 0 && /^\s*#/.test(file.lines[i])) {
            block.unshift(file.lines[i].trim());
            i--;
        }
        return block;
    }
    return [];
}

// read the value of a const, plain numbers and simple sums
function constValue(text) {
    const cleaned = text.replace(/\/\/.*$/, "").replace(/_/g, "").trim();
    if (!/^[0-9a-fA-FxXbB+\-*()\s<>|&]+$/.test(cleaned)) return null;
    try {
        const value = Function('"use strict"; return (' + cleaned + ")")();
        return Number.isFinite(value) ? value : null;
    } catch (e) {
        return null;
    }
}

// hex, decimal and (when small) binary of a number
function numberForms(value) {
    const unsigned = value < 0 ? value >>> 0 : value;
    let text = "0x" + unsigned.toString(16).toUpperCase() + " = " + value;
    if (value >= 0 && value < 65536) text += " = 0b" + value.toString(2);
    return text;
}

// the section "## name" from notes/<module>.md in the notes folder
function noteFor(root, def) {
    const file = path.join(root, "language", "vscode", "notes", def.file.module + ".md");
    let text;
    try {
        text = fs.readFileSync(file, "utf8");
    } catch (e) {
        return "";
    }
    const lines = text.split(/\r?\n/);
    const start = lines.findIndex((l) => l.trim() === "## " + def.name);
    if (start < 0) return "";
    let end = lines.findIndex((l, i) => i > start && /^## /.test(l));
    if (end < 0) end = lines.length;
    return lines.slice(start + 1, end).join("\n").trim();
}

// "path:line" counted from 1
function where(def) {
    return def.file.rel + ":" + (def.line + 1);
}

// "who called" lines, as a list of text lines
function callerLines(index, def, limit) {
    const names = [];
    const seen = new Set();
    for (const c of callersOf(index, def)) {
        const who = c.file.kind === "riv" ? (c.fn ? displayName(c.fn) : "(top level)") : c.label ? c.label.name : "(asm)";
        const text = who + "  " + c.file.rel + ":" + (c.line + 1);
        if (!seen.has(text)) {
            seen.add(text);
            names.push(text);
        }
    }
    const shown = names.slice(0, limit).map((t) => "- " + t);
    if (names.length > limit) shown.push("- and " + (names.length - limit) + " more");
    return shown;
}

// the whole hover as markdown text
function hoverMarkdown(index, def) {
    const out = [];
    const target = def.member ? def.member : null;

    if (target) {
        out.push("```rivet\n" + def.name + "::" + target.name + "  (" + target.value + ")\n```");
        if (target.comments.length) out.push(target.comments.join("  \n"));
        out.push("`" + def.file.rel + ":" + (target.line + 1) + "`");
        return out.join("\n\n");
    }

    out.push("```rivet\n" + def.text + "\n```");
    if (def.comments.length) out.push(def.comments.join("  \n"));

    if (def.kind === "const") {
        const value = constValue(def.valueText);
        if (value !== null) out.push("value: `" + numberForms(value) + "`");
    }
    if (def.kind === "enum") {
        out.push(def.members.map((m) => "`" + m.value + "` " + m.name).join("  \n"));
    }
    if (def.kind === "fn" && def.extern) {
        const key = def.file.isMain ? def.name : def.file.module + "." + def.name;
        const asm = asmComment(index, def.file.module, key);
        if (asm.length) out.push("```asm\n" + asm.join("\n") + "\n```");
    }

    out.push("`" + where(def) + "`");

    if (def.kind === "fn") {
        const callers = callerLines(index, def, 8);
        out.push(callers.length ? "**Called by:**\n" + callers.join("\n") : "**Called by:** nobody found");
    }

    const note = noteFor(index.root, def);
    if (note) out.push("**Notes:**\n\n" + note);
    return out.join("\n\n");
}

module.exports = {
    build, resolveToken, defAtLine, callersOf, outgoingOf, hoverMarkdown,
    displayName, nameColumn, fnAtLine, rank, noteFor,
};
