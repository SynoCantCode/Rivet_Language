# kernel_game.s: the code for libraries/kernel_game.riv.
# kernel_game.enter saves the kernel's registers and starts the game in user mode.
# kernel_game.leave loads them again, so to the kernel it looks like kernel_game.enter just returned.

.equ MPP_BITS, 0x1800
# mstatus bit 3, MIE: while it is 1 the cpu takes interrupts in machine mode
.equ MIE_BIT, 0x8
.equ GAME_START_RULE, 0x04000000
.equ GAME_END_RULE, 0x10000000
.equ UART2_RULE, 0x3C0C1FFF
.equ INPUT_RULE, 0x003FFFDF
.equ RULE_BYTES, 0x191B0F00
# the timer, 16 bytes at 0xE6000000, read only, so time.wait_ms works in a game
.equ TIMER_RULE, 0x39800001
.equ TIMER_RULE_BYTE, 0x19

    .text

.globl kernel_game.enter
.globl kernel_game.leave
.globl kernel_game.limit_memory

# kernel_game.enter: run the game at an address in user mode
# a0 = the address of the game's first instruction
# gives back a0 = the result kernel_game.leave was given
# step 1: save ra, sp and s0 to s11, the registers a caller expects unchanged after a call, and mstatus
# step 2: interrupts off (mstatus MIE, bit 3): an interrupt taken between writing mepc and mret writes its own address into mepc,
#         and then mret would jump to that address in user mode, inside the kernel: a crash (found 12-17, 3 launches in 40)
#         the saved mstatus has MIE as it was, kernel_game.leave puts it back
# step 3: mstatus bits 12 and 11 (MPP, 0x1800) say which mode mret goes to, 00 = user mode
# step 4: mepc says where mret goes, the game's first instruction
# step 5: fence.i, the game's code was just copied in as data
# step 6: a clean float state, round to nearest and no flags
# step 7: mret, into the game, interrupts are taken again in user mode

kernel_game.enter:
    la   t0, kernel_saved
    sw   ra, 0(t0)
    sw   sp, 4(t0)
    sw   s0, 8(t0)
    sw   s1, 12(t0)
    sw   s2, 16(t0)
    sw   s3, 20(t0)
    sw   s4, 24(t0)
    sw   s5, 28(t0)
    sw   s6, 32(t0)
    sw   s7, 36(t0)
    sw   s8, 40(t0)
    sw   s9, 44(t0)
    sw   s10, 48(t0)
    sw   s11, 52(t0)
    csrr t1, mstatus
    sw   t1, 56(t0)

    li   t1, MIE_BIT
    csrc mstatus, t1
    li   t1, MPP_BITS
    csrc mstatus, t1
    csrw mepc, a0
    fence.i
    csrw fcsr, zero
    mret

# kernel_game.leave: leave the game, the kernel carries on right after kernel_game.enter
# a0 = the result, kernel_game.enter gives it back
# it is called from the trap handler, so it runs on the trap stack, and that stack is dropped:
# mscratch gets the trap stack's top again, ready for the next trap
# then mstatus and every saved register come back, and ret returns to whoever called kernel_game.enter

kernel_game.leave:
    la   t0, trap_stack_top
    csrw mscratch, t0

    la   t0, kernel_saved
    lw   t1, 56(t0)
    csrw mstatus, t1
    lw   ra, 0(t0)
    lw   sp, 4(t0)
    lw   s0, 8(t0)
    lw   s1, 12(t0)
    lw   s2, 16(t0)
    lw   s3, 20(t0)
    lw   s4, 24(t0)
    lw   s5, 28(t0)
    lw   s6, 32(t0)
    lw   s7, 36(t0)
    lw   s8, 40(t0)
    lw   s9, 44(t0)
    lw   s10, 48(t0)
    lw   s11, 52(t0)
    ret

# kernel_game.limit_memory: the memory rules (pmp) for user mode, once before the first game
# takes nothing
# gives back nothing
# rule 0: pmpaddr0 = 0x1000_0000 / 4, the game's start. Its own byte is off, it only marks where rule 1 begins
# rule 1: pmpaddr1 = 0x4000_0000 / 4, the end of ddr3. Top of range (TOR): from rule 0's address up to here,
#         read, write and run. Its byte is 0x0F
# rule 2: uart2, 64 KB from 0xF030_0000. NAPOT: (0xF030_0000 / 4) with 0x1FFF in the low bits = 64 KB.
#         read and write, not run. Its byte is 0x1B
# rule 3: the input spot, 256 bytes from 0x00FF_FF00. NAPOT: (0x00FF_FF00 / 4) with 0x1F in the low bits = 256 bytes.
#         read only. Its byte is 0x19
# pmpcfg0 holds rules 0 to 3, one byte each: rule 0 in bits 7-0, rule 1 in 15-8, rule 2 in 23-16, rule 3 in 31-24
# anything else a game touches traps into the kernel

kernel_game.limit_memory:
    li   t0, GAME_START_RULE
    csrw pmpaddr0, t0
    li   t0, GAME_END_RULE
    csrw pmpaddr1, t0
    li   t0, UART2_RULE
    csrw pmpaddr2, t0
    li   t0, INPUT_RULE
    csrw pmpaddr3, t0
    li   t0, RULE_BYTES
    csrw pmpcfg0, t0
    li   t0, TIMER_RULE
    csrw pmpaddr4, t0
    li   t0, TIMER_RULE_BYTE
    csrw pmpcfg1, t0
    ret

# the kernel's registers while a game runs: ra, sp, s0 to s11, mstatus, 4 bytes each

    .bss
    .balign 4
kernel_saved:
    .space 60
