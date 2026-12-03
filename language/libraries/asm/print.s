# print.s: the code for the extern functions in libraries/print.lang.
# It is linked only into programs that say include print.
# These only use a0, a1 and t0-t1, and never touch ra.

    .text

# let the other files see these labels
.globl print.print
.globl print.putc

# print.print: print the string at address a0 that is a1 bytes long
print.print:
    li   t0, 0x10000000       # UART address
1:  beqz a1, 2f               # no bytes left
    lbu  t1, 0(a0)            # load one byte (unsigned)
    sb   t1, 0(t0)            # send it to the UART
    addi a0, a0, 1            # next byte
    addi a1, a1, -1           # one fewer to go
    j    1b
2:  ret

# print.putc: print the single character in a0
print.putc:
    li   t0, 0x10000000
    sb   a0, 0(t0)
    ret
