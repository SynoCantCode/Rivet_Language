# uart.s for qemu, the board's is in runtime

.equ QEMU_UART, 0x10000000

    .text

.globl runtime.send_byte

# runtime.send_byte: send one byte out the serial port
# a0 = the byte
runtime.send_byte:
    li   t0, QEMU_UART
    sb   a0, 0(t0)
    ret
