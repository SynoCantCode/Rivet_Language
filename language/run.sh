#!/usr/bin/env bash
# Compile, assemble, link and run a program on the board (or in QEMU with -qemu). Run it from the language folder.
#   Usage: ./run.sh programs/game.riv       compile it with rivetc first, then run it
#          ./run.sh programs/game.s          run an assembly file
#   Flags go after the file, as many as you like, in any order:
#          -tokens   print the tokens (the lexer's output), then stop
#          -ast      print the tree (the parser's output), then stop
#          -s        print the assembly rivetc wrote, then stop
#          -d        print the disassembly of the finished program, then run it
#          -hex      print the finished program's bytes in hex, then run it
#          -norun    build the finished program (build/NAME.elf) but don't run it
#          -trace    run it, then print every instruction the CPU ran, in order
#          -debug    run it paused inside gdb, to step through it one instruction at a time
#          -size     print how many bytes the finished program takes, at the end
#          -time     print how long building and running took, at the end
#          -card     put the fake SD card image in memory at 0x84000000 (made by runtime/qemu/make_card.py)
#          -board    the default: build it for the board's flash (runtime/board/), then write it into the flash
#                    (hardware/tools/flash.ps1) and power-cycle the board. With -norun: build build/board/NAME.bin only
#          -kernel   build the kernel to run from DDR3 (runtime/kernel/link.ld + the board's .s files), for the boot
#                    program to load from the card: build/kernel/NAME.bin, copy it onto the card as KERNEL.BIN. Never flashed
#          -qemu     build it for QEMU (runtime/qemu/) and run it there
#          -game     build a game for the kernel to load from the game card into DDR3 0x1000_0000
#                    (runtime/game/ + the board's uart.s and timer.s): build/game/NAME.bin, copy it onto the card. Never flashed
#   -card, -trace and -debug are for QEMU, use them with -qemu
#   Example: ./run.sh ../programs/os/kernel.riv -qemu -card
#            ./run.sh ../programs/os/kernel.riv -kernel
set -e

# -time: the clock when the script started, in nanoseconds
TIME_START=$(date +%s%N)

TC="${TC:-/c/drive/ucrt64/bin}"    # the RISC-V tools folder (full path on purpose: not on PATH); set TC to use another
GDB="${GDB:-/c/drive/mingw64/bin/gdb-multiarch}"   # the debugger for -debug; set GDB to use another
DIR="$(cd "$(dirname "$0")" && pwd)"
RIVETC="$DIR/compiler/build/rivetc.exe"
RT="$DIR/runtime"       # long_math.s for everyone, then one folder per flag: board, kernel, qemu, game
LIBS="$DIR/libraries"   # the files a program asks for with include, like console.riv (their assembly is in libraries/asm)
OS="$DIR/../programs/os"   # the os files, so programs outside it (like programs/tests) can include card, fat32 and the rest
FLAG_LIST="-tokens, -ast, -s, -d, -hex, -norun, -trace, -debug, -size, -time, -card, -board, -kernel, -qemu or -game"
if [ -z "$1" ]; then
    echo "Usage: run.sh file.riv|file.s [flags]   flags: $FLAG_LIST"
    exit 1
fi
SRC="${1//\\//}"          # accept Windows paths: programs\game.s -> programs/game.s

# read the flags after the file: each one turns one thing on
RIVET_OPTIONS=""          # passed on to rivetc
SHOW_ASM=no
SHOW_DISASM=no
SHOW_HEX=no
RUN_IT=yes
TRACE_IT=no
DEBUG_IT=no
SHOW_SIZE=no
SHOW_TIME=no
USE_CARD=no
LINK_FILE="$RT/board/link.ld"   # where things go: the board's flash + DLM, DDR3 + DLM with -kernel, QEMU's RAM with -qemu
RUNTIME_FILES=("$RT/long_math.s" "$RT"/board/*.s)   # the board's start.s, uart.s and timer.s, or QEMU's with -qemu
ON_BOARD=yes
OUT="$DIR/build/board"    # each kind keeps its own built files: build/board, build/kernel or build/qemu
STOP_AFTER_COMPILE=no     # -tokens, -ast and -s only print, they don't run the program
for FLAG in "${@:2}"; do
    case "$FLAG" in
        -tokens) RIVET_OPTIONS="$RIVET_OPTIONS --tokens"; STOP_AFTER_COMPILE=yes ;;
        -ast)    RIVET_OPTIONS="$RIVET_OPTIONS --ast";    STOP_AFTER_COMPILE=yes ;;
        -s)      SHOW_ASM=yes;                            STOP_AFTER_COMPILE=yes ;;
        -d)      SHOW_DISASM=yes ;;
        -hex)    SHOW_HEX=yes ;;
        -norun)  RUN_IT=no ;;
        -trace)  TRACE_IT=yes ;;
        -debug)  DEBUG_IT=yes ;;
        -size)   SHOW_SIZE=yes ;;
        -time)   SHOW_TIME=yes ;;
        -card)   USE_CARD=yes ;;
        -board)  ;;
        -kernel) LINK_FILE="$RT/kernel/link.ld"; OUT="$DIR/build/kernel"; RUN_IT=no ;;
        -game)   LINK_FILE="$RT/game/link.ld"; RUNTIME_FILES=("$RT/long_math.s" "$RT/game/start.s" "$RT/board/uart.s" "$RT/board/timer.s"); OUT="$DIR/build/game"; RUN_IT=no ;;
        -qemu)   LINK_FILE="$RT/qemu/link.ld"; RUNTIME_FILES=("$RT/long_math.s" "$RT"/qemu/*.s); ON_BOARD=no; OUT="$DIR/build/qemu" ;;
        *)       echo "run.sh: unknown flag $FLAG (use $FLAG_LIST)"; exit 1 ;;
    esac
done
mkdir -p "$OUT"

# step 0 (only for a .riv file): our compiler turns game.riv into game.s
if [ "${SRC%.riv}" != "$SRC" ]; then
    "$RIVETC" $RIVET_OPTIONS --lib "$RT" --lib "$LIBS" --lib "$OS" "$SRC"
    SRC="${SRC%.riv}.s"
fi

# -s: show the assembly file
if [ "$SHOW_ASM" = yes ]; then
    cat "$SRC"
fi
if [ "$STOP_AFTER_COMPILE" = yes ]; then
    exit 0
fi
NAME="$(basename "${SRC%.s}")"

AS="$TC/riscv64-unknown-elf-as -march=rv32imfd_zifencei -mabi=ilp32"   # f and d: the float and double instructions, zifencei: fence.i

# step 1: assemble each file alone, one .o each
$AS -o "$OUT/$NAME.o" "$SRC"                  # the program
OBJECTS=("$OUT/$NAME.o")    # a list, so a folder name with a space stays one path
# the runtime: the board's is every .s in runtime (start.s, uart.s, long_math.s)
# QEMU's swaps start.s for runtime/qemu's, and adds the parts only QEMU needs, like exit
for FILE in "${RUNTIME_FILES[@]}"; do
    PART="$OUT/rt_$(basename "${FILE%.s}").o"
    $AS -o "$PART" "$FILE"
    OBJECTS+=("$PART")
done
# the assembly of each library the program included: the compiler lists them at the bottom of the .s as "# link: FILE"
LINKS="$(sed -n 's/^# link: //p' "$SRC" | tr -d '\r')"
while IFS= read -r FILE; do
    if [ -z "$FILE" ]; then continue; fi
    PART="$OUT/lib_$(basename "${FILE%.s}").o"
    $AS -o "$PART" "$FILE"
    OBJECTS+=("$PART")
done <<END_OF_LINKS
$LINKS
END_OF_LINKS

# step 2: link all the .o files into one finished program (link.ld says where things go)
"$TC/riscv64-unknown-elf-ld" -m elf32lriscv --no-warn-rwx-segments -T "$LINK_FILE" \
    -o "$OUT/$NAME.elf" "${OBJECTS[@]}"
TIME_BUILT=$(date +%s%N)
TIME_RAN=$TIME_BUILT

if [ "$SHOW_DISASM" = yes ]; then
    "$TC/riscv64-unknown-elf-objdump" -d "$OUT/$NAME.elf"
fi

# -hex: the bytes of every part that gets loaded into memory
# each line is an address, 16 bytes in hex, then the same bytes as letters
if [ "$SHOW_HEX" = yes ]; then
    "$TC/riscv64-unknown-elf-objdump" -s -j .text -j .rodata -j .data "$OUT/$NAME.elf"
fi

# -size: add up the parts of the finished program that take room in memory
# (code, constants like strings, variables with a starting value, zeroed variables)
show_size() {
    if [ "$SHOW_SIZE" = yes ]; then
        "$TC/riscv64-unknown-elf-size" -A "$OUT/$NAME.elf" | awk '
            $1 == ".text"   { code = $2 }
            $1 == ".rodata" { constants = $2 }
            $1 == ".data"   { data = $2 }
            $1 == ".bss"    { zeroed = $2 }
            END { printf "[size: %d bytes = code %d + constants %d + data %d + zeroed %d]\n",
                  code + constants + data + zeroed, code, constants, data, zeroed }'
    fi
}

# -time: build = compile + assemble + link, run = the time inside QEMU
show_time() {
    if [ "$SHOW_TIME" = yes ]; then
        awk -v start="$TIME_START" -v built="$TIME_BUILT" -v ran="$TIME_RAN" 'BEGIN {
            printf "[time: build %.2f s, run %.2f s]\n", (built - start) / 1e9, (ran - built) / 1e9 }'
    fi
}

# -trace: QEMU wrote one line per instruction it ran, with the instruction's address
# this looks each address up in the disassembly and prints the instruction itself
show_trace() {
    "$TC/riscv64-unknown-elf-objdump" -d "$OUT/$NAME.elf" > "$OUT/$NAME.dis"
    awk '
        # first file, the disassembly: remember each instruction and each label by its address
        FNR == NR {
            if ($0 ~ /^[0-9a-f]+ <.*>:$/) { label[$1] = $2 }
            else if ($1 ~ /^[0-9a-f]+:$/) {
                address = substr($1, 1, length($1) - 1)
                text = $0
                sub(/^[^\t]*\t[^\t]*\t/, "", text)
                instruction[address] = text
            }
            next
        }
        # second file, the log: lines look like  Trace 0: HOST [FLAGS/ADDRESS/...]
        /^Trace/ {
            split($4, part, "/")
            address = substr(part[2], length(part[2]) - 7)
            if (!(address in instruction)) { next }
            padded = "00000000" address
            padded = substr(padded, length(padded) - 7)
            if (padded in label) { printf "\n%s\n", label[padded] }
            count = count + 1
            printf "%6d  %s:  %s\n", count, address, instruction[address]
        }
        END { printf "\n[trace: %d instructions ran]\n", count }
    ' "$OUT/$NAME.dis" "$OUT/$NAME.trace.log"
}

# the board (and -kernel): the flash and the card take raw bytes, not an .elf: objcopy keeps only the bytes, in flash order from 0x80000000
# (code, strings, then .data's starting values), then flash.ps1 writes them at the flash's 6 MB
if [ "$ON_BOARD" = yes ]; then
    "$TC/riscv64-unknown-elf-objcopy" -O binary "$OUT/$NAME.elf" "$OUT/$NAME.bin"
    show_size
    if [ "$RUN_IT" = no ]; then
        echo "[built $OUT/$NAME.bin, not flashed]"
        exit 0
    fi
    BIN="$OUT/$NAME.bin"
    if command -v cygpath > /dev/null; then BIN="$(cygpath -w "$BIN")"; fi
    powershell -NoProfile -ExecutionPolicy Bypass -File "$DIR/../hardware/tools/flash.ps1" "$BIN"
    echo "[flashed $NAME.bin: power-cycle the board (or load the console's .fs again) to run it, it prints on COM11]"
    exit 0
fi

# -norun: stop here, the finished program is in build/
if [ "$RUN_IT" = no ]; then
    echo "[built $OUT/$NAME.elf, not run]"
    show_size
    show_time
    exit 0
fi

# -card: QEMU copies the card image into memory at 0x84000000 before the program starts
# (programs/os/drivers/card.riv reads and writes it there). Made once, then reused;
# delete build/card.img to get a fresh one. Anything written to it is gone when QEMU stops
QEMU_CARD=()
if [ "$USE_CARD" = yes ]; then
    CARD_IMAGE="$OUT/card.img"
    if [ ! -f "$CARD_IMAGE" ]; then
        python "$RT/qemu/make_card.py" "$CARD_IMAGE"
    fi
    if command -v cygpath > /dev/null; then CARD_IMAGE="$(cygpath -m "$CARD_IMAGE")"; fi
    QEMU_CARD=(-device "loader,file=$CARD_IMAGE,addr=0x84000000,force-raw=on")
fi

# -debug: QEMU starts paused and waits for gdb, and the program's own output goes to a file
# so it doesn't mix with what you type. Useful gdb commands:
#   si             run one instruction        i r a0 sp      show registers
#   b *main        stop when main is reached  c              continue to the next stop
#   x/8xw $sp      show 8 words at the stack  q              quit
if [ "$DEBUG_IT" = yes ]; then
    # QEMU is a Windows program here, so the file name after "file:" has to be a Windows path
    OUTPUT_FILE="$OUT/$NAME.output.txt"
    if command -v cygpath > /dev/null; then OUTPUT_FILE="$(cygpath -m "$OUTPUT_FILE")"; fi
    "$TC/qemu-system-riscv32" -M virt -bios none -display none -monitor none \
        -serial "file:$OUTPUT_FILE" "${QEMU_CARD[@]}" -kernel "$OUT/$NAME.elf" -s -S &
    QEMU_PID=$!
    echo "[debug: stops at the program's first instruction. si = one instruction, b *main = stop at main, c = continue, i r = registers, q = quit]"
    "$GDB" -q -iex "set osabi none" "$OUT/$NAME.elf" \
        -ex "set architecture riscv:rv32" \
        -ex "target remote localhost:1234" \
        -ex "display/i \$pc" \
        -ex "tbreak *_start" -ex "continue" || true
    kill $QEMU_PID 2>/dev/null || true
    echo "----- what the program printed -----"
    cat "$OUT/$NAME.output.txt"
    echo
    exit 0
fi

if [ "$SHOW_DISASM" = yes ] || [ "$SHOW_HEX" = yes ]; then
    echo "----- running -----"
fi

# -trace: one instruction at a time, and log each one's address
QEMU_EXTRA=()
if [ "$TRACE_IT" = yes ]; then
    QEMU_EXTRA=(-accel tcg,one-insn-per-tb=on -d exec,nochain -D "$OUT/$NAME.trace.log")
fi

# step 3: run it. 10 s limit so a program stuck in a loop can't hang the terminal
status=0
/usr/bin/timeout 10 "$TC/qemu-system-riscv32" -M virt -bios none -nographic "${QEMU_EXTRA[@]}" "${QEMU_CARD[@]}" -kernel "$OUT/$NAME.elf" || status=$?
TIME_RAN=$(date +%s%N)
if [ $status -eq 124 ]; then echo "[TIMEOUT: program never exited]"; fi
echo "[exit code $status]"
if [ "$TRACE_IT" = yes ]; then
    show_trace
fi
show_size
show_time
exit $status
