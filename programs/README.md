# programs/

The console's software, written in Rivet: what goes on the micro SD card and runs on the console.

| Folder | What it is |
|---|---|
| `os/` | the operating system. `kernel.riv` is its base layer: every trap lands there |
| `games/` | the console's games (empty for now) |

Run the kernel in QEMU from `../language/`: `./run.sh ../programs/os/kernel.riv`.
