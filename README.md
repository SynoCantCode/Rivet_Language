# Rivet

Rivet is my own programming language, and `rivetc` is its compiler. I'm making it for a game console I'm building. Rivet files end in `.riv`. The
compiler is written in C++ and turns programs into RISC-V assembly.

The language puts types first like C++, doesn't use semicolons, and closes every block with its own end word.

## Documentation

- [Compiler Information](docs/compiler-information.pdf) (PDF): how the compiler works, stage by stage (lexer, parser, checker, code generator), with real output, and how the assembly runs
- [Library Manual](docs/library-manual.pdf) (PDF): how to run a program and every flag of `run.sh`, then the runtime (the parts that differ between the board and QEMU) and every library function (`print`, `mem`, `math`, `fmath`, `string`, `time`, `input`, `gpu`, `place`, `camera`, `light`, `text`, `game`, `kinematics`, `thing`, `shadow` (shadows drawn by the GPU), `sound` (8 voices, mono and stereo, pan, fades, streaming a song from the card), and for the operating system `cpu`, `trap`, `os`, `kernel_game`); the VS Code extension in `language/vscode` also shows `.TTX` textures and `.TRR` triangle records: what it does, how it works, and its RISC-V assembly
- [Kernel Manual](docs/kernel-manual.pdf) (PDF): the console's OS written in Rivet: start-up and the boot program, the full memory map, traps and system calls, the SD card driver and FAT32, running games in user mode with memory protection, the save and load system calls, the GPU driver and its system calls, loading files (the DMA, many-block card reads into a double buffer, and background loading on the game card's interrupt), the sound mixer (8 voices, stereo, fades, streaming) and the launch race that crashed games and its fix, game uploads over the serial line, and how it's tested in QEMU and on the board

## Progress reports

- [Progress Report 1, early December 2026](docs/progress/progress-report-1.pdf) (PDF): the whole console project from 6 November to 2 December, including this language and its compiler
- [Progress Report 2, 11 December 2026](docs/progress/progress-report-2.pdf) (PDF): 3 to 11 December, including the first games written in Rivet, the GPU library and the compiler's types across files

```
fn int add(int a, int b)
    int total = a + b
    return total
endfn
```

The lexer, the parser and the checker are finished. The parser reads a whole file into a tree: functions, structs, enums and classes (with `private` and a parent), if / elif / else, while and for blocks, declarations (`const int MAX = 100`, `Player^ p`, `char grid[8][8]`), calls, fields and indexes (`players[2].hp`), enum choices (`State::Walk`), lists, strings, casts (`count as float`) and math with the right order of operations. The checker then looks for mistakes in meaning: names that were never declared or are used outside their block, values of the wrong type, mixed types in math, numbers too big for their type (`char c = 500`), wrong inputs in a call, functions that don't return what they promised, fields that don't exist, storing into a `const`, and using a `private` member from outside its class. Every mistake is printed with its line number and which step found it. `language/compiler/build/rivetc.exe --tokens --ast FILE` prints the tokens and the tree.

The code generator covers the whole language as it's designed today. `language/compiler/build/rivetc.exe game.riv` writes `game.s`, RISC-V assembly, next to the source. It handles functions with inputs and calls (any number of inputs), local and global variables, `if` / `elif` / `else`, `while`, `for`, `break` and `continue`, math and comparisons, `char`, `short`, `int` and `long` at their real sizes (signed and unsigned), `float` and `double` on the CPU's float unit, `as` between all of them, strings, pointers (`&x`, `p^`), `load` and `store` for reaching hardware by address, `include` (`include print` then `print.print("hi")`; an included file's `extern` functions get their code from an assembly file with the same name, and a name found both next to the program and in a library folder is an error instead of a guess), arrays with any number of dimensions, the bit words `AND` `OR` `XOR` `NOT` `SHL` `SHR`, structs, enums and classes with inheritance. Every instruction it writes has a comment saying which part of the generator printed it. It does a first round of speed-ups: plain local variables and loop counters stay in registers, comparisons branch directly and simple math goes straight into its register. It saves only the registers a function uses. A file can read (never change) another file's variables and arrays. Printing, and dividing or shifting a `long`, call small assembly routines that live in `language/libraries` and `language/runtime`.

## Folders

| Folder | What's in it |
|---|---|
| `language/compiler` | the compiler: `src/` (C++) and its `Makefile` |
| `language/libraries` | the libraries a program can `include` (`print`, `mem`, `math`, `fmath`, `string`, `time`; for games `gpu`, `input`, `place`, `camera`, `light`, `text`, `game`, all at once with `include gamelibs`; for the operating system `cpu`, `trap`, `os`, `kernel_game`): each is a `.riv` file, written in Rivet or as `extern` lines with hand-written RISC-V assembly in `asm/` |
| `language/runtime` | the start-up code, linker scripts and the few routines that differ per machine, one folder per kind of program: `board/` (programs in the board's flash), `kernel/` (the kernel, loaded into DDR3), `game/` (games, loaded by the kernel), `qemu/` (QEMU) |
| `language/vscode` | a VS Code extension: colours, hover help, go to definition and call hierarchy for `.riv` files, and hover help for RISC-V instructions in `.s` files |
| `programs` | the console's software written in Rivet: `programs/os` is the operating system (the boot program and the kernel), `programs/games` is where its games will go |

## Building and running

To build the compiler you need g++ and make. Run `make` in `language/compiler` and it builds `build/rivetc.exe`.

`language/run.sh game.riv` compiles a program, assembles and links it with the runtime and its libraries. With no flag (or `-board`) it is built for the board's flash and written into it; `-kernel` builds the kernel for the boot program to load from the SD card, `-game` builds a game for the kernel to load, and `-qemu` builds it for QEMU and runs it there. It needs the RISC-V GNU tools (`riscv64-unknown-elf-as`, `-ld`) and `qemu-system-riscv32`; set `TC` to the folder they are in.
