/* Memory layout for QEMU's "virt" machine: RAM starts at 0x80000000. */
OUTPUT_ARCH(riscv)
ENTRY(_start)

MEMORY { RAM (rwx) : ORIGIN = 0x80000000, LENGTH = 16M }

SECTIONS {
    /* ALIGN(4): start each section at an address divisible by 4, so words (4 bytes) are never split */
    .text   : ALIGN(4) { *(.text.start) *(.text*) } > RAM   /* code; _start goes first */
    .rodata : ALIGN(4) { *(.rodata*) } > RAM                /* constants, strings */
    .data   : ALIGN(4) { *(.data*) } > RAM                  /* initialized variables */
    .bss    : ALIGN(4) { *(.bss*) *(COMMON) } > RAM         /* zeroed variables */

    . = ALIGN(16);
    . = . + 64K;                                   /* 64 KB stack */
    _stack_top = .;                                /* stack grows down from here */
}
