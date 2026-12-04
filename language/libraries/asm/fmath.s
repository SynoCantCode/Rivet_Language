# fmath.s: the code for the extern functions in libraries/fmath.riv.

    .text

.globl fmath.abs
.globl fmath.min
.globl fmath.max
.globl fmath.sqrt
.globl fmath.clamp
.globl fmath.sign
.globl fmath.pow
.globl fmath.random
.globl fmath.sin
.globl fmath.cos

# fmath.abs: x without its minus sign
# fa0 = x
# gives back fa0 = x with the sign bit cleared

fmath.abs:
    fabs.s fa0, fa0
    ret

# fmath.min: the smaller of two floats
# fa0 = a
# fa1 = b
# gives back fa0 = the smaller one

fmath.min:
    fmin.s fa0, fa0, fa1
    ret

# fmath.max: the bigger of two floats
# fa0 = a
# fa1 = b
# gives back fa0 = the bigger one

fmath.max:
    fmax.s fa0, fa0, fa1
    ret

# fmath.sqrt: the square root of x
# fa0 = x
# gives back fa0 = the square root

fmath.sqrt:
    fsqrt.s fa0, fa0
    ret

# fmath.clamp: keep x between low and high
# fa0 = x
# fa1 = low
# fa2 = high
# gives back fa0 = low if x is below low, high if x is above high, x if not

fmath.clamp:
    fmax.s fa0, fa0, fa1
    fmin.s fa0, fa0, fa2
    ret

# fmath.sign: which side of 0.0 x is on
# fa0 = x
# gives back fa0 = -1.0, 0.0 or 1.0

fmath.sign:
    fmv.w.x ft0, x0
    flt.s t0, ft0, fa0
    flt.s t1, fa0, ft0
    sub t0, t0, t1
    fcvt.s.w fa0, t0
    ret

# fmath.pow: base multiplied by itself n times
# fa0 = base
# a0 = n (0 or more)
# gives back fa0 = base to the power n

fmath.pow:
    li t0, 1
    fcvt.s.w ft0, t0
pow_loop:
    beqz a0, pow_done
    fmul.s ft0, ft0, fa0
    addi a0, a0, -1
    j pow_loop
pow_done:
    fmv.s fa0, ft0
    ret

# fmath.random: a random float from 0.0 up to (not including) 1.0
# takes nothing
# gives back fa0 = the number
# uses math.random and keeps its top 24 bits, the most a float holds exactly
# AI gen function
fmath.random:
    addi sp, sp, -16
    sw ra, 12(sp)

    call math.random

    srli a0, a0, 8
    fcvt.s.wu fa0, a0

    li t0, 16777216
    fcvt.s.w ft0, t0
    fdiv.s fa0, fa0, ft0

    lw ra, 12(sp)
    addi sp, sp, 16
    ret

# fmath.sin: the sine of an angle in radians
# fa0 = angle
# gives back fa0 = the sine, from -1.0 to 1.0
# step 1: take away whole turns so the angle is from -pi to pi
# step 2: fold it to -pi/2 to pi/2 where the sine has the same answer
# step 3: work out x - x^3/6 + x^5/120 - x^7/5040 + x^9/362880

fmath.sin:
    la t0, two_pi
    flw ft0, 0(t0)
    fdiv.s ft1, fa0, ft0
    fcvt.w.s t1, ft1, rne
    fcvt.s.w ft1, t1
    fmul.s ft1, ft1, ft0
    fsub.s fa0, fa0, ft1

    la t0, half_pi
    flw ft0, 0(t0)
    la t0, pi
    flw ft2, 0(t0)
    flt.s t1, ft0, fa0
    beqz t1, sin_not_above
    fsub.s fa0, ft2, fa0
sin_not_above:
    fneg.s ft0, ft0
    flt.s t1, fa0, ft0
    beqz t1, sin_folded
    fneg.s ft2, ft2
    fsub.s fa0, ft2, fa0
sin_folded:

    fmul.s ft1, fa0, fa0
    la t0, sin_x9
    flw ft3, 0(t0)
    la t0, sin_x7
    flw ft4, 0(t0)
    fmul.s ft3, ft3, ft1
    fadd.s ft3, ft3, ft4
    la t0, sin_x5
    flw ft4, 0(t0)
    fmul.s ft3, ft3, ft1
    fadd.s ft3, ft3, ft4
    la t0, sin_x3
    flw ft4, 0(t0)
    fmul.s ft3, ft3, ft1
    fadd.s ft3, ft3, ft4
    la t0, one
    flw ft4, 0(t0)
    fmul.s ft3, ft3, ft1
    fadd.s ft3, ft3, ft4
    fmul.s fa0, fa0, ft3
    ret

# fmath.cos: the cosine of an angle in radians
# fa0 = angle
# gives back fa0 = the cosine, from -1.0 to 1.0
# cos is sin a quarter turn later

fmath.cos:
    la t0, half_pi
    flw ft0, 0(t0)
    fadd.s fa0, fa0, ft0
    j fmath.sin


    .data

two_pi:  .float 6.28318531
pi:      .float 3.14159265
half_pi: .float 1.57079633
one:     .float 1.0
sin_x3:  .float -0.166666667
sin_x5:  .float 0.00833333333
sin_x7:  .float -0.000198412698
sin_x9:  .float 0.00000275573192
