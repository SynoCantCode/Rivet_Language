/* link.ld for the kernel (run.sh -kernel), the boot program loads it into DDR3 */
/* the same as link.ld, but the code lives in DDR3 instead of flash */
OUTPUT_ARCH(riscv)
ENTRY(_start)

/* DDR3: the boot program copies the file here, 16 MB in, above the 3 frame buffers (0 - 11 MB) */
/* and up to the end of the os's 128 MB. DLM: as in the board's link.ld */
MEMORY {
    DDR3  (rwx) : ORIGIN = 0x01000000, LENGTH = 112M
    DLM   (rw)  : ORIGIN = 0xA0200000, LENGTH = 64K
}

SECTIONS {
    /* code and constants, _start first since the boot program jumps to the start of the file */
    .text   : ALIGN(4) { *(.text.start) *(.text*) } > DDR3
    .rodata : ALIGN(4) { *(.rodata*) } > DDR3

    /* lives in DLM, its starting values are in the file right after .rodata */
    .data   : ALIGN(4) { *(.data*) } > DLM AT > DDR3
    _data_start = ADDR(.data);
    _data_end   = ADDR(.data) + SIZEOF(.data);
    _data_stored = LOADADDR(.data);

    .bss    : ALIGN(4) { *(.bss*) *(COMMON) } > DLM
    _bss_start = ADDR(.bss);
    _bss_end   = ADDR(.bss) + SIZEOF(.bss);

    _stack_top = ORIGIN(DLM) + LENGTH(DLM);
}
