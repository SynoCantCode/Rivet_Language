# programs/

The console's software, written in Rivet: what goes on the micro SD card and runs on the console.

| Folder | What it is |
|---|---|
| `os/` | the operating system |
| `games/` | the console's games (empty for now) |

Run the kernel in QEMU from `../language/`: `./run.sh ../programs/os/kernel.riv`.

`os/kernel.s` and `os/boot.s` are the assembly `rivetc` writes for `kernel.riv` and `boot.riv`, kept here so you can
read what the compiler produces. Don't edit them: every build writes them again.
