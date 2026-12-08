# uart.s for the board, qemu's is in runtime/qemu

.equ UART2_BASE, 0xF0300000
.equ UART_SEND, 0x20
.equ UART_STATUS, 0x34
.equ SEND_READY_BIT, 0x20

    .text

.globl runtime.send_byte

# runtime.send_byte: send one byte out the serial port
# a0 = the byte
# waits until the port can take it
runtime.send_byte:
    li   t0, UART2_BASE
1:  lw   t1, UART_STATUS(t0)
    andi t1, t1, SEND_READY_BIT
    beqz t1, 1b
    sw   a0, UART_SEND(t0)
    ret
