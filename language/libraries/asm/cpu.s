# cpu.s: the code for the extern functions in libraries/cpu.riv.
# These use the CSR instructions: csrr reads a CSR, csrw writes one,
# csrs turns bits on and csrc turns bits off (csrsi and csrci take the bits as a small number).

    .text

.globl cpu.interrupts_on
.globl cpu.interrupts_off
.globl cpu.timer_on
.globl cpu.timer_off
.globl cpu.external_on
.globl cpu.external_off
.globl cpu.cause
.globl cpu.trap_mode
.globl cpu.trap_address
.globl cpu.trap_value
.globl cpu.set_trap_address
.globl cpu.wait
.globl cpu.jump_to
.globl cpu.cache_write_back
.globl cpu.cache_empty
.globl cpu.syscall

# cpu.interrupts_on: allow interrupts
# takes nothing
# gives back nothing
# bit 3 of mstatus is MIE, the switch for all interrupts, and 8 is that bit

cpu.interrupts_on:
    csrsi mstatus, 8
    ret

# cpu.interrupts_off: block all interrupts
# takes nothing
# gives back nothing

cpu.interrupts_off:
    csrci mstatus, 8
    ret

# cpu.timer_on: allow the timer interrupt
# takes nothing
# gives back nothing
# bit 7 of mie is MTIE, the switch for the timer only, and 128 is that bit
# 128 is too big for csrsi so it goes through t0

cpu.timer_on:
    li t0, 128
    csrs mie, t0
    ret

# cpu.timer_off: block the timer interrupt
# takes nothing
# gives back nothing

cpu.timer_off:
    li t0, 128
    csrc mie, t0
    ret

# cpu.external_on: allow interrupts from devices (they come through the plic)
# takes nothing
# gives back nothing
# bit 11 of mie is MEIE, the switch for device interrupts, and 2048 is that bit

cpu.external_on:
    li t0, 2048
    csrs mie, t0
    ret

# cpu.external_off: block interrupts from devices
# takes nothing
# gives back nothing

cpu.external_off:
    li t0, 2048
    csrc mie, t0
    ret

# cpu.cause: why the last trap happened
# takes nothing
# gives back the number from mcause in a0

cpu.cause:
    csrr a0, mcause
    ret

# cpu.trap_mode: which mode the last trap came from
# takes nothing
# gives back a0 = mstatus.MPP (bits 12 and 11): 0 = user, 3 = machine
# the cpu writes the mode it came from there on every trap

cpu.trap_mode:
    csrr a0, mstatus
    srli a0, a0, 11
    andi a0, a0, 3
    ret

# cpu.trap_address: where the program was when the last trap happened
# takes nothing
# gives back the address from mepc in a0

cpu.trap_address:
    csrr a0, mepc
    ret

# cpu.trap_value: the last trap's extra value
# takes nothing
# gives back mtval in a0: for a bad load or store the address it tried

cpu.trap_value:
    csrr a0, mtval
    ret

# cpu.set_trap_address: change where the program carries on after a trap
# a0 = the address
# gives back nothing

cpu.set_trap_address:
    csrw mepc, a0
    ret

# cpu.wait: sleep until an interrupt is waiting
# takes nothing
# gives back nothing

cpu.wait:
    wfi
    ret

# cpu.jump_to: run the code at an address, never comes back
# a0 = the address
# fence.i: the data cache's changes go out to ddr3, the instruction cache forgets its old code
# so the cpu fetches the new code fresh from ddr3

cpu.jump_to:
    fence.i
    jr   a0

# cpu.cache_write_back: changed data cache lines go out to ddr3
# takes nothing
# gives back nothing
# 0x7CC is mcctlcommand, Andes' cache command CSR
# command 7 = L1D_WB_ALL: write back all, the lines stay in the cache
# machine mode only

cpu.cache_write_back:
    li   t0, 7
    csrw 0x7CC, t0
    ret

# cpu.cache_empty: copy every changed line out to ddr3, then empty the data cache
# takes nothing
# gives back nothing
# command 6 = L1D_WBINVAL_ALL: write back all, then drop every line
# machine mode only

cpu.cache_empty:
    li   t0, 6
    csrw 0x7CC, t0
    ret

# cpu.syscall: ask the kernel for something
# a0 = the number of the system call
# a1 to a6 = its six inputs, 0 for the ones that system call does not use
# gives back the kernel's answer in a0
# the kernel expects the number in a7 and the inputs in a0 to a5
# so the number goes to a7 first and then every input moves down one register
# the order matters: each register is copied out before the next line writes over it
# ecall causes a trap on purpose and the kernel's handle_trap does the work
# the answer is in a0 when the program carries on after the ecall

cpu.syscall:
    mv a7, a0
    mv a0, a1
    mv a1, a2
    mv a2, a3
    mv a3, a4
    mv a4, a5
    mv a5, a6
    ecall
    ret
