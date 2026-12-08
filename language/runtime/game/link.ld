/* link.ld for games (run.sh -game): the kernel loads the game's file into DDR3 at 0x1000_0000 */
/* everything of the game lives there: code, strings, variables and its stack. DLM is the kernel's */
OUTPUT_ARCH(riscv)
ENTRY(_start)

/* the game gets all of DDR3 from 0x1000_0000 to the end (0x4000_0000), 768 MB */
/* below 0x1000_0000 is the os and the GPU's tile lists */
MEMORY {
    GAME (rwx) : ORIGIN = 0x10000000, LENGTH = 768M
}

SECTIONS {
    /* _start first, the kernel jumps to the start of the file */
    .text   : ALIGN(4) { *(.text.start) *(.text*) } > GAME
    .rodata : ALIGN(4) { *(.rodata*) } > GAME

    /* the variables are loaded right where they live, nothing to copy */
    .data   : ALIGN(4) { *(.data*) } > GAME

    /* zeroed variables, start.s fills them with 0 */
    .bss    : ALIGN(4) { *(.bss*) *(COMMON) } > GAME
    _bss_start = ADDR(.bss);
    _bss_end   = ADDR(.bss) + SIZEOF(.bss);

    /* the stack grows down from the top of DDR3 */
    _stack_top = ORIGIN(GAME) + LENGTH(GAME);
}
