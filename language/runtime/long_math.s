# long_math.s: math on a long that takes too many instructions to write at every use.
# It is linked into every program.

    .text

# let the other files see these labels
.globl long_divide_unsigned
.globl long_remainder_unsigned
.globl long_divide
.globl long_remainder
.globl long_shift_left
.globl long_shift_right
.globl long_shift_right_unsigned

# AI gen div functions for long

long_divide_unsigned:
    li   t0, 0
    li   t1, 0
    li   t2, 64
long_divide_lap:
    srli t4, t1, 31
    slli t1, t1, 1
    srli t3, t0, 31
    or   t1, t1, t3
    slli t0, t0, 1
    srli t3, a1, 31
    or   t0, t0, t3
    slli a1, a1, 1
    srli t3, a0, 31
    or   a1, a1, t3
    slli a0, a0, 1
    bnez t4, long_divide_fits
    bltu t1, a3, long_divide_next
    bne  t1, a3, long_divide_fits
    bltu t0, a2, long_divide_next
long_divide_fits:
    sltu t3, t0, a2
    sub  t0, t0, a2
    sub  t1, t1, a3
    sub  t1, t1, t3
    ori  a0, a0, 1
long_divide_next:
    addi t2, t2, -1
    bnez t2, long_divide_lap
    mv   a2, t0
    mv   a3, t1
    ret

long_remainder_unsigned:
    addi sp, sp, -16
    sw   ra, 12(sp)
    call long_divide_unsigned
    mv   a0, a2
    mv   a1, a3
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

long_divide:
    addi sp, sp, -16
    sw   ra, 12(sp)
    xor  t0, a1, a3
    sw   t0, 8(sp)
    bgez a1, long_divide_left_ok
    snez t0, a0
    neg  a0, a0
    neg  a1, a1
    sub  a1, a1, t0
long_divide_left_ok:
    bgez a3, long_divide_right_ok
    snez t0, a2
    neg  a2, a2
    neg  a3, a3
    sub  a3, a3, t0
long_divide_right_ok:
    call long_divide_unsigned
    lw   t0, 8(sp)
    bgez t0, long_divide_done
    snez t0, a0
    neg  a0, a0
    neg  a1, a1
    sub  a1, a1, t0
long_divide_done:
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret

long_remainder:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   a1, 8(sp)
    bgez a1, long_remainder_left_ok
    snez t0, a0
    neg  a0, a0
    neg  a1, a1
    sub  a1, a1, t0
long_remainder_left_ok:
    bgez a3, long_remainder_right_ok
    snez t0, a2
    neg  a2, a2
    neg  a3, a3
    sub  a3, a3, t0
long_remainder_right_ok:
    call long_divide_unsigned
    mv   a0, a2
    mv   a1, a3
    lw   t0, 8(sp)
    bgez t0, long_remainder_done
    snez t0, a0
    neg  a0, a0
    neg  a1, a1
    sub  a1, a1, t0
long_remainder_done:
    lw   ra, 12(sp)
    addi sp, sp, 16
    ret


# AI gen shift functions for long

long_shift_left:
    andi a2, a2, 63
    beqz a2, 3f
    li   t0, 32
    bgeu a2, t0, 1f
    sub  t0, t0, a2
    srl  t1, a0, t0
    sll  a1, a1, a2
    or   a1, a1, t1
    sll  a0, a0, a2
    ret
1:  sub  a2, a2, t0
    sll  a1, a0, a2
    li   a0, 0
3:  ret

long_shift_right_unsigned:
    andi a2, a2, 63
    beqz a2, 3f
    li   t0, 32
    bgeu a2, t0, 1f
    sub  t0, t0, a2
    sll  t1, a1, t0
    srl  a0, a0, a2
    or   a0, a0, t1
    srl  a1, a1, a2
    ret
1:  sub  a2, a2, t0
    srl  a0, a1, a2
    li   a1, 0
3:  ret

long_shift_right:
    andi a2, a2, 63
    beqz a2, 3f
    li   t0, 32
    bgeu a2, t0, 1f
    sub  t0, t0, a2
    sll  t1, a1, t0
    srl  a0, a0, a2
    or   a0, a0, t1
    sra  a1, a1, a2
    ret
1:  sub  a2, a2, t0
    sra  a0, a1, a2
    srai a1, a1, 31
3:  ret
