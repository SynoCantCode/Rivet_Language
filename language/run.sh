#!/usr/bin/env bash
# Compile, assemble, link and run a program in QEMU. Run it from the language folder.
#   Usage: ./run.sh programs/game.riv       compile it with rivetc first, then run it
#          ./run.sh programs/game.s          run an assembly file
#   Flags go after the file, as many as you like, in any order:
#          -tokens   print the tokens (the lexer's output), then stop
#          -ast      print the tree (the parser's output), then stop
#          -s        print the assembly rivetc wrote, then stop
#          -d        print the disassembly of the finished program, then run it
#          -norun    build the finished program (build/NAME.elf) but don't run it
#   Example: ./run.sh tests/hello.riv -ast -s
#            ./run.sh tests/hello.riv -d -norun
set -e

TC="${TC:-/c/drive/ucrt64/bin}"    # the RISC-V tools folder (full path on purpose: not on PATH); set TC to use another
DIR="$(cd "$(dirname "$0")" && pwd)"
RIVETC="$DIR/compiler/build/rivetc.exe"
RT="$DIR/runtime"       # start.s, long_math.s and link.ld live here: part of every program
LIBS="$DIR/libraries"   # the files a program asks for with include, like console.riv (their assembly is in libraries/asm)
if [ -z "$1" ]; then
    echo "Usage: run.sh file.riv|file.s [-tokens] [-ast] [-s] [-d] [-norun]"
    exit 1
fi
SRC="${1//\\//}"          # accept Windows paths: programs\game.s -> programs/game.s
OUT="$DIR/build"
mkdir -p "$OUT"

# read the flags after the file: each one turns one thing on
RIVET_OPTIONS=""          # passed on to rivetc
SHOW_ASM=no
SHOW_DISASM=no
RUN_IT=yes
STOP_AFTER_COMPILE=no     # -tokens, -ast and -s only print, they don't run the program
for FLAG in "${@:2}"; do
    case "$FLAG" in
        -tokens) RIVET_OPTIONS="$RIVET_OPTIONS --tokens"; STOP_AFTER_COMPILE=yes ;;
        -ast)    RIVET_OPTIONS="$RIVET_OPTIONS --ast";    STOP_AFTER_COMPILE=yes ;;
        -s)      SHOW_ASM=yes;                            STOP_AFTER_COMPILE=yes ;;
        -d)      SHOW_DISASM=yes ;;
        -norun)  RUN_IT=no ;;
        *)       echo "run.sh: unknown flag $FLAG (use -tokens, -ast, -s, -d or -norun)"; exit 1 ;;
    esac
done

# step 0 (only for a .riv file): our compiler turns game.riv into game.s
if [ "${SRC%.riv}" != "$SRC" ]; then
    "$RIVETC" $RIVET_OPTIONS --lib "$RT" --lib "$LIBS" "$SRC"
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

AS="$TC/riscv64-unknown-elf-as -march=rv32imfd -mabi=ilp32"   # f and d: the float and double instructions

# step 1: assemble each file alone, one .o each
$AS -o "$OUT/$NAME.o" "$SRC"                  # the program
OBJECTS=("$OUT/$NAME.o")    # a list, so a folder name with a space stays one path
# every .s file in runtime, and in runtime/qemu (the parts only QEMU needs, like exit)
for FILE in "$RT"/*.s "$RT"/qemu/*.s; do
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
"$TC/riscv64-unknown-elf-ld" -m elf32lriscv --no-warn-rwx-segments -T "$RT/link.ld" \
    -o "$OUT/$NAME.elf" "${OBJECTS[@]}"

if [ "$SHOW_DISASM" = yes ]; then
    "$TC/riscv64-unknown-elf-objdump" -d "$OUT/$NAME.elf"
fi

# -norun: stop here, the finished program is in build/
if [ "$RUN_IT" = no ]; then
    echo "[built $OUT/$NAME.elf, not run]"
    exit 0
fi
if [ "$SHOW_DISASM" = yes ]; then
    echo "----- running -----"
fi

# step 3: run it. 10 s limit so a program stuck in a loop can't hang the terminal
status=0
/usr/bin/timeout 10 "$TC/qemu-system-riscv32" -M virt -bios none -nographic -kernel "$OUT/$NAME.elf" || status=$?
if [ $status -eq 124 ]; then echo "[TIMEOUT: program never exited]"; fi
echo "[exit code $status]"
exit $status
