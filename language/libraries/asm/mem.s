# mem.s: the code for the extern functions in libraries/mem.lang.

    .text

.globl mem.fill
.globl mem.copy
.globl mem.move
.globl mem.equal

# mem.fill: set a1 bytes starting at address a0 to the byte in a2
# a0 = start address
# a1 = how many bytes
# a2 = the byte to write
# gives back nothing

mem.fill:

fill_loop:
    beqz a1, fill_done # no bytes left, STOP!!!

    sb a2, 0(a0)
    addi a0, a0, 1
    addi a1, a1, -1

    j fill_loop
# go back to top
fill_done:

    ret

# mem.copy: copy a1 bytes from address a2 to address a0
# a0 = dest address (where the bytes go)
# a1 = how many bytes
# a2 = source address (where the bytes come from)
# gives back nothing

mem.copy:

fill_copy:
    beqz a1, copy_done # no bytes left

    lbu t0, 0(a2)
    sb t0, 0(a0)
    addi a0, a0, 1
    addi a2, a2, 1
    addi a1, a1, -1

    j fill_copy

copy_done:
    
    ret


# mem.move:
# a0 = dest address (where the bytes go)
# a1 = how many bytes
# a2 = source address (where the bytes come from)
# gives back nothing

mem.move:

bgtu a0, a2, move_right # move right
j fill_copy # move left

move_right:

add a0, a0, a1
addi a0, a0, -1
add a2, a2, a1
addi a2, a2, -1

move_loop:

    beqz a1, copy_done

    lbu t0, 0(a2)
    sb t0, 0(a0)
    addi a0, a0, -1
    addi a2, a2, -1
    addi a1, a1, -1

    j move_loop





# mem.equal: are the a1 bytes at a0 the same as the a1 bytes at a2
# a0 = first address
# a1 = how many bytes
# a2 = second address
# gives back a0 = 1 if all the same, 0 if not

mem.equal:

equal_start:

beqz a1, equal_end

lb t0, 0(a0)
lb t1, 0(a2)

addi a0, a0, 1
addi a2, a2, 1
addi a1, a1, -1

beq t0, t1, equal_start

j unequal_end

unequal_end:

li a0, 0
    ret

equal_end:

li a0, 1
    ret
