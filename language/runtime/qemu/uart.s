# uart.s for qemu, the board's is in runtime

.equ QEMU_UART, 0x10000000

    .text

.globl runtime.send_byte
.globl serial.has_byte
.globl serial.get_byte

# runtime.send_byte: send one byte out the serial port
# a0 = the byte
runtime.send_byte:
    li   t0, QEMU_UART
    sb   a0, 0(t0)
    ret

# serial.has_byte: 1 if a byte has come in, 0 if not (QEMU's uart: line status at 5, bit 0)
serial.has_byte:
    li   t0, QEMU_UART
    lbu  a0, 5(t0)
    andi a0, a0, 1
    ret

# serial.get_byte: the byte that came in (QEMU's uart: the data at 0)
serial.get_byte:
    li   t0, QEMU_UART
    lbu  a0, 0(t0)
    ret
