# os.s: the code for the extern functions in libraries/os.riv.
# Each function is one system call. The number in a7 says which one,
# and it has to match the kernel's Syscall enum in programs/os/kernel.riv:
#   0 = Sleep
#   1 = Exit

    .text

.globl os.sleep
.globl os.exit

# os.sleep: wait ms thousandths of a second
# a0 = ms, already where the kernel looks for the first input
# gives back nothing
# the kernel's handle_trap does the waiting

os.sleep:
    li a7, 0
    ecall
    ret

# os.exit: the game is done
# a0 = code, how it ended (0 = fine)
# never comes back, the kernel takes over

os.exit:
    li a7, 1
    ecall
    ret
