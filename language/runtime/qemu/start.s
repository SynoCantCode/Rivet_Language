# start.s for QEMU (run.sh uses it with -qemu): the first code that runs. It is linked into every program.
# It is the only thing in the .text.start section, and link.ld puts that section first,
# so _start sits at the address where the CPU begins.

.section .text.start
.globl _start

_start:
    la   sp, _stack_top       # set up the stack, once
    li   t0, 0x2000           # the float unit is off after reset
    csrs mstatus, t0          # switch it on, or the first float instruction would stop the CPU
    call main                 # run the program's main
    j    exit                 # main's answer is in a0: stop with it as the exit code
