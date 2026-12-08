# print.s: the code for the extern functions in libraries/print.riv.
# It is linked only into programs that say include print.
# These only use a0-a1 and t0-t3 (and the float registers in fnum).

    .text

# let the other files see these labels
.globl print.print
.globl print.putc
.globl print.nl
.globl print.num
.globl print.hex
.globl print.fnum

# print.print: print the string at address a0 that is a1 bytes long
# each byte goes to runtime.send_byte (runtime/board/uart.s on the board, runtime/qemu/uart.s in QEMU)
# send_byte only uses a0 and t0-t1, so the address and count wait in t2 and t3
print.print:
    addi sp, sp, -16
    sw   ra, 12(sp)
    mv   t2, a0               # the next byte's address
    mv   t3, a1               # how many bytes are left
1:  beqz t3, 2f               # no bytes left
    lbu  a0, 0(t2)            # load one byte (unsigned)
    call runtime.send_byte    # send it
    addi t2, t2, 1            # next byte
    addi t3, t3, -1           # one fewer to go
    j    1b
2:  lw   ra, 12(sp)
    addi sp, sp, 16
    ret

# print.putc: print the single character in a0
print.putc:
    j    runtime.send_byte

# print.nl: end the line
# takes nothing
# gives back nothing
# 10 is the new line letter

print.nl:
    li a0, 10
    j print.putc

# print.num: print a whole number as its digits like 512 or -512
# a0 = the number
# gives back nothing
# the digits come out last one first so they are written into the
# stack chunk from its end going back, then print.print prints them
# a negative number is flipped first and gets a - put in front at the end

print.num:
    addi sp, sp, -16
    sw ra, 12(sp)

    li t3, 0
    bgez a0, num_start
    li t3, 1
    sub a0, x0, a0

num_start:
    addi t0, sp, 11
    li t1, 10

num_loop:
    addi t0, t0, -1
    remu t2, a0, t1
    addi t2, t2, 48
    sb t2, 0(t0)
    divu a0, a0, t1
    bnez a0, num_loop

    beqz t3, num_print
    addi t0, t0, -1
    li t2, 45
    sb t2, 0(t0)

num_print:
    addi a1, sp, 11
    sub a1, a1, t0
    mv a0, t0
    call print.print

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# print.hex: print a number in hex always as 8 digits like 0x0000001F
# a0 = the number
# gives back nothing
# each hex digit is 4 bits: andi 15 keeps the low 4 and srli 4 drops them
# the digits are written from the end of the stack chunk going back
# then 0x goes in front and print.print prints all 10 bytes

print.hex:
    addi sp, sp, -16
    sw ra, 12(sp)

    addi t0, sp, 10
    li t1, 8
    li t3, 10

hex_loop:
    addi t0, t0, -1
    andi t2, a0, 15
    blt t2, t3, hex_small
    addi t2, t2, 55
    j hex_store
hex_small:
    addi t2, t2, 48
hex_store:
    sb t2, 0(t0)
    srli a0, a0, 4
    addi t1, t1, -1
    bnez t1, hex_loop

    li t2, 120
    sb t2, 1(sp)
    li t2, 48
    sb t2, 0(sp)

    mv a0, sp
    li a1, 10
    call print.print

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# print.fnum: print a float with places digits after the dot, rounded
# fa0 = x
# a0 = places (0 or more)
# gives back nothing
# step 1: a negative x prints - and is flipped
# step 2: round by adding half of the last place (0.005 for 2 places)
# step 3: the whole part goes to print.num, then a dot
# step 4: each digit after the dot: fraction x 10, the whole part is the digit
# places and the fraction are kept on the stack because the calls can change registers

# AI Gen print.fnum
print.fnum:
    addi sp, sp, -16
    sw ra, 12(sp)
    sw a0, 8(sp)
    fsw fa0, 4(sp)

    fmv.w.x ft0, x0
    flt.s t0, fa0, ft0
    beqz t0, fnum_round
    li a0, 45
    call print.putc
    flw fa0, 4(sp)
    fneg.s fa0, fa0

fnum_round:
    la t0, fnum_half
    flw ft1, 0(t0)
    la t0, fnum_ten
    flw ft2, 0(t0)
    lw t1, 8(sp)
fnum_half_loop:
    beqz t1, fnum_whole
    fdiv.s ft1, ft1, ft2
    addi t1, t1, -1
    j fnum_half_loop

fnum_whole:
    fadd.s fa0, fa0, ft1
    fcvt.w.s a0, fa0, rtz
    fcvt.s.w ft0, a0
    fsub.s ft0, fa0, ft0
    fsw ft0, 4(sp)
    call print.num

    lw t1, 8(sp)
    beqz t1, fnum_done
    li a0, 46
    call print.putc

fnum_digit_loop:
    lw t1, 8(sp)
    beqz t1, fnum_done
    addi t1, t1, -1
    sw t1, 8(sp)
    flw ft0, 4(sp)
    la t0, fnum_ten
    flw ft2, 0(t0)
    fmul.s ft0, ft0, ft2
    fcvt.w.s a0, ft0, rtz
    fcvt.s.w ft1, a0
    fsub.s ft0, ft0, ft1
    fsw ft0, 4(sp)
    addi a0, a0, 48
    call print.putc
    j fnum_digit_loop

fnum_done:
    lw ra, 12(sp)
    addi sp, sp, 16
    ret


    .data

fnum_half: .float 0.5
fnum_ten:  .float 10.0
