/* link.ld for the board (run.sh, the default): code runs from flash, variables and the stack live in DLM */
OUTPUT_ARCH(riscv)
ENTRY(_start)

/* flash: the cpu starts at 0x80000000, read only. DLM: 64 KB of fast data memory, lost at power off */
MEMORY {
    FLASH (rx)  : ORIGIN = 0x80000000, LENGTH = 2M
    DLM   (rw)  : ORIGIN = 0xA0200000, LENGTH = 64K
}

SECTIONS {
    /* code and constants stay in flash */
    .text   : ALIGN(4) { *(.text.start) *(.text*) } > FLASH
    .rodata : ALIGN(4) { *(.rodata*) } > FLASH

    /* lives in DLM, its starting values are stored in flash right after .rodata */
    /* start.s copies them from _data_stored to _data_start, up to _data_end */
    .data   : ALIGN(4) { *(.data*) } > DLM AT > FLASH
    _data_start = ADDR(.data);
    _data_end   = ADDR(.data) + SIZEOF(.data);
    _data_stored = LOADADDR(.data);

    /* zeroed variables, in DLM after .data, start.s fills them with 0 */
    .bss    : ALIGN(4) { *(.bss*) *(COMMON) } > DLM
    _bss_start = ADDR(.bss);
    _bss_end   = ADDR(.bss) + SIZEOF(.bss);

    /* the stack takes the rest of DLM, it grows down from the top */
    _stack_top = ORIGIN(DLM) + LENGTH(DLM);
}
