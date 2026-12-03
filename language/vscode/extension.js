// hover over a RISC-V instruction, register or assembler word in a .s file to see what it means
const vscode = require("vscode");
const { instructions, registers, directives } = require("./riscv_words");

function activate(context) {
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
}

function deactivate() {}

module.exports = { activate, deactivate };
