# uart.s for the board, qemu's is in runtime/qemu

.equ UART2_BASE, 0xF0300000
.equ UART_SEND, 0x20
.equ UART_STATUS, 0x34
.equ SEND_READY_BIT, 0x20
.equ BYTE_WAITING_BIT, 0x01

    .text

.globl runtime.send_byte
.globl serial.has_byte
.globl serial.get_byte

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

# serial.has_byte: 1 if a byte has come in, 0 if not (never waits)
serial.has_byte:
    li   t0, UART2_BASE
    lw   a0, UART_STATUS(t0)
    andi a0, a0, BYTE_WAITING_BIT
    ret

# serial.get_byte: the byte that came in (call has_byte first: it does not wait)
serial.get_byte:
    li   t0, UART2_BASE
    lw   a0, UART_SEND(t0)
    andi a0, a0, 0xFF
    ret
