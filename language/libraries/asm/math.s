# math.s: the code for the extern functions in libraries/math.riv.

    .text

.globl math.abs
.globl math.min
.globl math.max
.globl math.clamp
.globl math.sign
.globl math.random
.globl math.random_between
.globl math.sqrt
.globl math.pow
.globl math.sin
.globl math.cos

# math.abs: x without its minus sign
# a0 = x
# gives back a0 = x if x is 0 or more, -x if not

math.abs:

    bgez a0, abs_done

    sub a0, x0, a0

abs_done:
    ret


# math.min/max: the smaller/larger of two numbers
# a0 = a
# a1 = b
# gives back a0 = the smaller one

math.min:

ble a0, a1, min_return

mv a0, a1

min_return:
    ret

math.max:

bge a0, a1, max_return

mv a0, a1

max_return:
    ret

# math.clamp: keep x between low and high
# a0 = x
# a1 = low
# a2 = high
# gives back a0 = low if x is below low, high if x is above high, x if not

math.clamp:
bge a0, a2, clamp_too_high
ble a0, a1, clamp_too_low
ret
clamp_too_high:
    mv a1, a2
    j math.min
clamp_too_low:
    j math.max




# math.sign: which side of 0 a number is on
# a0 = x
# gives back a0 = -1, 0 or 1

math.sign:

    beqz a0, sign_zero
    bgtz a0, sign_pos
    li a0, -1
    ret

sign_pos:
li a0, 1
sign_zero:
    ret

# math.random: a new random number every call (xorshift)
# takes nothing
# gives back a0 = the number
# the last number is kept in random_state below

# AI Gen math.random using shifts
math.random:
    la   t0, random_state     # t0 = the address of the last number
    lw   a0, 0(t0)            # a0 = the last number

    slli t1, a0, 13           # t1 = a copy moved left 13
    xor  a0, a0, t1           # mix it in

    srli t1, a0, 17           # t1 = a copy moved right 17 (zeros come in)
    xor  a0, a0, t1           # mix it in

    slli t1, a0, 5            # t1 = a copy moved left 5
    xor  a0, a0, t1           # mix it in

    sw   a0, 0(t0)            # keep it for next time
    ret                       # a0 = the new number

# math.random_between: a random number from low to high, both included
# a0 = low
# a1 = high
# gives back a0 = the number

math.random_between:

    addi sp, sp, -16
    sw ra, 12(sp)
    sw a0, 8(sp)
    sw a1, 4(sp)

    call math.random

    lw t0, 8(sp)
    lw t1, 4(sp)

    sub t1, t1, t0
    addi t1, t1, 1
    remu a0, a0, t1
    add a0, a0, t0

    lw ra, 12(sp)
    addi sp, sp, 16

    ret

# math.pow: base multiplied by itself n times
# a0 = base
# a1 = n (0 or more)
# gives back a0 = base to the power n (n = 0 gives 1)

math.pow:
    mv t0, a0
    li a0, 1

pow_loop:
    beqz a1, pow_done
    mul a0, a0, t0
    addi a1, a1, -1
    j pow_loop

pow_done:
    ret

# math.sqrt: the square root of x, rounded down
# a0 = x (0 or more, below 0 gives 0)
# gives back a0 = the biggest number whose square is x or less
# bit by bit: one answer bit per step, 16 steps at most, no multiply
# t0 = the answer so far, t1 = the bit being tried (a power of 4), t2 = answer + bit

math.sqrt:
    blez a0, sqrt_zero
    li   t0, 0
    li   t1, 0x40000000

# start at the biggest power of 4 that is not above x
sqrt_find_top:
    bleu t1, a0, sqrt_step
    srli t1, t1, 2
    j    sqrt_find_top

sqrt_step:
    beqz t1, sqrt_done
    add  t2, t0, t1
    bltu a0, t2, sqrt_bit_off
    # the bit is in the answer: take it off x
    sub  a0, a0, t2
    srli t0, t0, 1
    add  t0, t0, t1
    j    sqrt_next

sqrt_bit_off:
    srli t0, t0, 1

sqrt_next:
    srli t1, t1, 2
    j    sqrt_step

sqrt_done:
    mv   a0, t0
    ret

sqrt_zero:
    li   a0, 0
    ret


# math.sin: sin of an angle, looked up in sin_table below
# a0 = angle (256 steps is one full turn)
# gives back a0 = sin scaled by 256 (from -256 to 256)

math.sin:
    andi a0, a0, 255
    slli a0, a0, 1
    la t0, sin_table
    add t0, t0, a0
    lh a0, 0(t0)
    ret

# math.cos: cos of an angle (sin a quarter turn ahead)
# a0 = angle (256 steps is one full turn)
# gives back a0 = cos scaled by 256 (from -256 to 256)

math.cos:
    addi a0, a0, 64
    j math.sin


# the memory part: values that stay between calls
    .data

# the last random number (must never be 0)
random_state:
    .word 12345

# sin of every angle 0 to 255, scaled by 256 (2 bytes each, 8 angles per line)
sin_table:
    .half 0, 6, 13, 19, 25, 31, 38, 44
    .half 50, 56, 62, 68, 74, 80, 86, 92
    .half 98, 104, 109, 115, 121, 126, 132, 137
    .half 142, 147, 152, 157, 162, 167, 172, 177
    .half 181, 185, 190, 194, 198, 202, 206, 209
    .half 213, 216, 220, 223, 226, 229, 231, 234
    .half 237, 239, 241, 243, 245, 247, 248, 250
    .half 251, 252, 253, 254, 255, 255, 256, 256
    .half 256, 256, 256, 255, 255, 254, 253, 252
    .half 251, 250, 248, 247, 245, 243, 241, 239
    .half 237, 234, 231, 229, 226, 223, 220, 216
    .half 213, 209, 206, 202, 198, 194, 190, 185
    .half 181, 177, 172, 167, 162, 157, 152, 147
    .half 142, 137, 132, 126, 121, 115, 109, 104
    .half 98, 92, 86, 80, 74, 68, 62, 56
    .half 50, 44, 38, 31, 25, 19, 13, 6
    .half 0, -6, -13, -19, -25, -31, -38, -44
    .half -50, -56, -62, -68, -74, -80, -86, -92
    .half -98, -104, -109, -115, -121, -126, -132, -137
    .half -142, -147, -152, -157, -162, -167, -172, -177
    .half -181, -185, -190, -194, -198, -202, -206, -209
    .half -213, -216, -220, -223, -226, -229, -231, -234
    .half -237, -239, -241, -243, -245, -247, -248, -250
    .half -251, -252, -253, -254, -255, -255, -256, -256
    .half -256, -256, -256, -255, -255, -254, -253, -252
    .half -251, -250, -248, -247, -245, -243, -241, -239
    .half -237, -234, -231, -229, -226, -223, -220, -216
    .half -213, -209, -206, -202, -198, -194, -190, -185
    .half -181, -177, -172, -167, -162, -157, -152, -147
    .half -142, -137, -132, -126, -121, -115, -109, -104
    .half -98, -92, -86, -80, -74, -68, -62, -56
    .half -50, -44, -38, -31, -25, -19, -13, -6
