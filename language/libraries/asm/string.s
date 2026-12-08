# string.s: the code for the extern functions in libraries/string.riv.

    .text

.globl string.equal
.globl string.to_int
.globl string.starts_with
.globl string.join
.globl string.find
.globl string.slice
.globl string.make

# string.equal: true if both strings have the same letters
# a0 = address of a's letters
# a1 = how many letters a has
# a2 = address of b's letters
# a3 = how many letters b has
# gives back 1 (true) or 0 (false) in a0
# step 1: different lengths can never be equal
# step 2: walk both one letter at a time and stop at the first difference

string.equal:
    bne a1, a3, equal_no

equal_loop:
    beqz a1, equal_yes
    lbu t0, 0(a0)
    lbu t1, 0(a2)
    bne t0, t1, equal_no
    addi a0, a0, 1
    addi a2, a2, 1
    addi a1, a1, -1
    j equal_loop

equal_yes:
    li a0, 1
    ret

equal_no:
    li a0, 0
    ret

# string.to_int: the number the letters spell, like "512" gives 512
# a0 = address of the letters
# a1 = how many letters
# gives back the number in a0
# a - in front makes it negative
# stops at the first letter that is not a digit
# t0 = the number being built
# t1 = the letter we are on, then its digit
# t3 = 1 if there was a - in front

string.to_int:
    li t0, 0
    li t3, 0
    beqz a1, to_int_done
    lbu t1, 0(a0)
    li t2, 45
    bne t1, t2, to_int_loop
    li t3, 1
    addi a0, a0, 1
    addi a1, a1, -1

to_int_loop:
    beqz a1, to_int_sign
    lbu t1, 0(a0)
    addi t1, t1, -48
    li t2, 9
    bgtu t1, t2, to_int_sign
    li t2, 10
    mul t0, t0, t2
    add t0, t0, t1
    addi a0, a0, 1
    addi a1, a1, -1
    j to_int_loop

to_int_sign:
    beqz t3, to_int_done
    sub t0, x0, t0

to_int_done:
    mv a0, t0
    ret

# string.starts_with: true if s begins with the letters of front
# a0 = address of s's letters
# a1 = how many letters s has
# a2 = address of front's letters
# a3 = how many letters front has
# gives back 1 (true) or 0 (false) in a0
# step 1: a front longer than s can never fit
# step 2: walk front's letters and stop at the first one that is different in s

string.starts_with:
    bgtu a3, a1, starts_no

starts_loop:
    beqz a3, starts_yes
    lbu t0, 0(a0)
    lbu t1, 0(a2)
    bne t0, t1, starts_no
    addi a0, a0, 1
    addi a2, a2, 1
    addi a3, a3, -1
    j starts_loop

starts_yes:
    li a0, 1
    ret

starts_no:
    li a0, 0
    ret

# string.join: a's letters then b's letters copied into dest
# a0 = address of dest
# a1 = room: how many bytes dest has
# a2 = address of a's letters
# a3 = how many letters a has
# a4 = address of b's letters
# a5 = how many letters b has
# gives back a string: a0 = dest, a1 = how many letters were copied
# stops when room runs out so nothing past dest is written
# t0 = where the next letter gets written
# t1 = the first address past dest

string.join:
    mv t0, a0
    add t1, a0, a1

join_a:
    beqz a3, join_b
    bgeu t0, t1, join_done
    lbu t2, 0(a2)
    sb t2, 0(t0)
    addi a2, a2, 1
    addi t0, t0, 1
    addi a3, a3, -1
    j join_a

join_b:
    beqz a5, join_done
    bgeu t0, t1, join_done
    lbu t2, 0(a4)
    sb t2, 0(t0)
    addi a4, a4, 1
    addi t0, t0, 1
    addi a5, a5, -1
    j join_b

join_done:
    sub a1, t0, a0
    ret

# string.find: where the letter c first appears in s
# a0 = address of s's letters
# a1 = how many letters s has
# a2 = the letter to look for
# gives back its position in a0 (the first letter is position 0), or -1 if it is not there
# t0 = the position we are on

string.find:
    andi a2, a2, 255
    li t0, 0

find_loop:
    beq t0, a1, find_none
    add t1, a0, t0
    lbu t2, 0(t1)
    beq t2, a2, find_found
    addi t0, t0, 1
    j find_loop

find_found:
    mv a0, t0
    ret

find_none:
    li a0, -1
    ret

# string.slice: the part of s that begins at start and is count letters long
# a0 = address of s's letters
# a1 = how many letters s has
# a2 = start: the position of the first letter to keep
# a3 = count: how many letters to keep
# gives back a string: a0 = address of the part, a1 = its length
# no letters are copied, the answer points into s
# a start or count past the end is cut back to fit

string.slice:
    bleu a2, a1, slice_start_ok
    mv a2, a1

slice_start_ok:
    sub t0, a1, a2
    bleu a3, t0, slice_count_ok
    mv a3, t0

slice_count_ok:
    add a0, a0, a2
    mv a1, a3
    ret

# string.make: a string from an address and a length
# a0 = the address of the first letter
# a1 = how many letters
# gives back a string: a0 = its address, a1 = its length
# a string is exactly those two values, already in a0 and a1, so there is nothing to do

string.make:
    ret
