# start.s for games (run.sh -game): the first code of a game, the kernel jumps here in user mode
# the kernel already set up the caches, the float unit and the uart, so a game only sets up its own memory

.equ EXIT_SYSCALL, 1
# the kernel's Syscall enum (programs/os/ecall_handlers/syscalls.riv) and libraries/asm/os.s use the same number

.section .text.start
.globl _start

_start:
    # 1. the game's own stack, at the top of DDR3 (0x4000_0000)
    la   sp, _stack_top

    # 2. zero the game's zeroed variables (.bss)
    la   t0, _bss_start
    la   t1, _bss_end
zero_bss:
    bgeu t0, t1, run_main
    sw   zero, 0(t0)
    addi t0, t0, 4
    j    zero_bss

    # 3. run the game, main's answer comes back in a0
run_main:
    call main

    # 4. main returned, ask the kernel to end the game with that answer (the exit syscall, a0 = code)
    li   a7, EXIT_SYSCALL
    ecall
stop:
    j    stop
