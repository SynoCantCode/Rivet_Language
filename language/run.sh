#!/usr/bin/env bash
# Compile, assemble, link and run a program in QEMU. Run it from the language folder.
#   Usage: ./run.sh programs/game.lang       compile it with langc first, then run it
#          ./run.sh programs/game.s          run an assembly file
#          add -d at the end to also print the disassembly
set -e

TC="${TC:-/c/drive/ucrt64/bin}"    # the RISC-V tools folder (full path on purpose: not on PATH); set TC to use another
DIR="$(cd "$(dirname "$0")" && pwd)"
LANGC="$DIR/compiler/build/langc.exe"
RT="$DIR/runtime"       # start.s, long_math.s and link.ld live here: part of every program
LIBS="$DIR/libraries"   # the files a program asks for with include, like console.lang (their assembly is in libraries/asm)
if [ -z "$1" ]; then
    echo "Usage: run.sh file.lang|file.s [-d]"
    exit 1
fi
SRC="${1//\\//}"          # accept Windows paths: programs\game.s -> programs/game.s
OUT="$DIR/build"
mkdir -p "$OUT"

# step 0 (only for a .lang file): our compiler turns game.lang into game.s
if [ "${SRC%.lang}" != "$SRC" ]; then
    "$LANGC" --lib "$RT" --lib "$LIBS" "$SRC"
    SRC="${SRC%.lang}.s"
fi
NAME="$(basename "${SRC%.s}")"

AS="$TC/riscv64-unknown-elf-as -march=rv32imfd -mabi=ilp32"   # f and d: the float and double instructions

# step 1: assemble each file alone, one .o each
$AS -o "$OUT/$NAME.o" "$SRC"                  # the program
OBJECTS="$OUT/$NAME.o"
# every .s file in runtime, and in runtime/qemu (the parts only QEMU needs, like exit)
for FILE in "$RT"/*.s "$RT"/qemu/*.s; do
    PART="$OUT/rt_$(basename "${FILE%.s}").o"
    $AS -o "$PART" "$FILE"
    OBJECTS="$OBJECTS $PART"
done
# the assembly of each library the program included: the compiler lists them at the bottom of the .s as "# link: FILE"
LINKS="$(sed -n 's/^# link: //p' "$SRC" | tr -d '\r')"
while IFS= read -r FILE; do
    if [ -z "$FILE" ]; then continue; fi
    PART="$OUT/lib_$(basename "${FILE%.s}").o"
    $AS -o "$PART" "$FILE"
    OBJECTS="$OBJECTS $PART"
done <<END_OF_LINKS
$LINKS
END_OF_LINKS

# step 2: link all the .o files into one finished program (link.ld says where things go)
"$TC/riscv64-unknown-elf-ld" -m elf32lriscv --no-warn-rwx-segments -T "$RT/link.ld" \
    -o "$OUT/$NAME.elf" $OBJECTS

if [ "$2" = "-d" ]; then
    "$TC/riscv64-unknown-elf-objdump" -d "$OUT/$NAME.elf"
    echo "----- running -----"
fi

# step 3: run it. 10 s limit so a program stuck in a loop can't hang the terminal
status=0
/usr/bin/timeout 10 "$TC/qemu-system-riscv32" -M virt -bios none -nographic -kernel "$OUT/$NAME.elf" || status=$?
if [ $status -eq 124 ]; then echo "[TIMEOUT: program never exited]"; fi
echo "[exit code $status]"
exit $status
