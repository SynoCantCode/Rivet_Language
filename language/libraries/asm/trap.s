# trap.s: the code for libraries/trap.riv.
# A trap is the CPU stopping what it runs and jumping to a handler:
# an interrupt (the timer, a device), a system call (ecall) or a crash (a bad instruction).

    .text

.globl trap.setup
.globl trap_stack_top

# trap.setup: tell the CPU where to jump when a trap happens
# takes nothing
# gives back nothing
# mtvec holds the address the CPU jumps to, here trap_entry
# mscratch holds the top of the trap stack, the kernel's own stack for traps

trap.setup:
    la t0, trap_entry
    csrw mtvec, t0
    la t0, trap_stack_top
    csrw mscratch, t0
    ret

# trap_entry: the CPU jumps here on every trap
# the code that was running did not expect this so every register must come back unchanged
# step 0: swap to the trap stack, so a broken program stack can't break the kernel
#         csrrw swaps sp and mscratch: sp = the trap stack, mscratch = the program's sp
# step 1: make 384 bytes of room on the trap stack
# step 2: save all 31 ordinary registers and all 32 float registers into it
# step 3: call handle_trap, a function the program has to have, written in Rivet
#         a0 = why it happened (mcause)
#         a1 = where the program was (mepc)
#         a2 = the address of the saved registers
# step 4: load every register back, fcsr after the float registers (a cpu quirk: fscsr right after its lw gets the wrong value)
# step 5: give the room back, swap back to the program's stack, and return with mret
# the room:
#   0            the float status register (fcsr)
#   4 x k        ordinary register number k, 4 bytes each (k = 1 to 31, so a0 is at 40)
#   128 + 8 x k  float register number k, 8 bytes each (k = 0 to 31)
# the sp slot (8) holds the stack pointer the program had, read from mscratch
# .align 2 puts trap_entry at an address that divides by 4 as mtvec needs

    .align 2
trap_entry:
    csrrw sp, mscratch, sp
    addi sp, sp, -384

    sw ra, 4(sp)
    sw gp, 12(sp)
    sw tp, 16(sp)
    sw t0, 20(sp)
    sw t1, 24(sp)
    sw t2, 28(sp)
    sw s0, 32(sp)
    sw s1, 36(sp)
    sw a0, 40(sp)
    sw a1, 44(sp)
    sw a2, 48(sp)
    sw a3, 52(sp)
    sw a4, 56(sp)
    sw a5, 60(sp)
    sw a6, 64(sp)
    sw a7, 68(sp)
    sw s2, 72(sp)
    sw s3, 76(sp)
    sw s4, 80(sp)
    sw s5, 84(sp)
    sw s6, 88(sp)
    sw s7, 92(sp)
    sw s8, 96(sp)
    sw s9, 100(sp)
    sw s10, 104(sp)
    sw s11, 108(sp)
    sw t3, 112(sp)
    sw t4, 116(sp)
    sw t5, 120(sp)
    sw t6, 124(sp)
    csrr t0, mscratch
    sw t0, 8(sp)

    fsd ft0, 128(sp)
    fsd ft1, 136(sp)
    fsd ft2, 144(sp)
    fsd ft3, 152(sp)
    fsd ft4, 160(sp)
    fsd ft5, 168(sp)
    fsd ft6, 176(sp)
    fsd ft7, 184(sp)
    fsd fs0, 192(sp)
    fsd fs1, 200(sp)
    fsd fa0, 208(sp)
    fsd fa1, 216(sp)
    fsd fa2, 224(sp)
    fsd fa3, 232(sp)
    fsd fa4, 240(sp)
    fsd fa5, 248(sp)
    fsd fa6, 256(sp)
    fsd fa7, 264(sp)
    fsd fs2, 272(sp)
    fsd fs3, 280(sp)
    fsd fs4, 288(sp)
    fsd fs5, 296(sp)
    fsd fs6, 304(sp)
    fsd fs7, 312(sp)
    fsd fs8, 320(sp)
    fsd fs9, 328(sp)
    fsd fs10, 336(sp)
    fsd fs11, 344(sp)
    fsd ft8, 352(sp)
    fsd ft9, 360(sp)
    fsd ft10, 368(sp)
    fsd ft11, 376(sp)
    frcsr t0
    sw t0, 0(sp)

    csrr a0, mcause
    csrr a1, mepc
    mv a2, sp
    call handle_trap

    lw t0, 0(sp)
    fld ft0, 128(sp)
    fld ft1, 136(sp)
    fld ft2, 144(sp)
    fld ft3, 152(sp)
    fld ft4, 160(sp)
    fld ft5, 168(sp)
    fld ft6, 176(sp)
    fld ft7, 184(sp)
    fld fs0, 192(sp)
    fld fs1, 200(sp)
    fld fa0, 208(sp)
    fld fa1, 216(sp)
    fld fa2, 224(sp)
    fld fa3, 232(sp)
    fld fa4, 240(sp)
    fld fa5, 248(sp)
    fld fa6, 256(sp)
    fld fa7, 264(sp)
    fld fs2, 272(sp)
    fld fs3, 280(sp)
    fld fs4, 288(sp)
    fld fs5, 296(sp)
    fld fs6, 304(sp)
    fld fs7, 312(sp)
    fld fs8, 320(sp)
    fld fs9, 328(sp)
    fld fs10, 336(sp)
    fld fs11, 344(sp)
    fld ft8, 352(sp)
    fld ft9, 360(sp)
    fld ft10, 368(sp)
    fld ft11, 376(sp)
    # fcsr last: right after its lw the cpu writes the wrong value
    fscsr t0

    lw ra, 4(sp)
    lw gp, 12(sp)
    lw tp, 16(sp)
    lw t0, 20(sp)
    lw t1, 24(sp)
    lw t2, 28(sp)
    lw s0, 32(sp)
    lw s1, 36(sp)
    lw a0, 40(sp)
    lw a1, 44(sp)
    lw a2, 48(sp)
    lw a3, 52(sp)
    lw a4, 56(sp)
    lw a5, 60(sp)
    lw a6, 64(sp)
    lw a7, 68(sp)
    lw s2, 72(sp)
    lw s3, 76(sp)
    lw s4, 80(sp)
    lw s5, 84(sp)
    lw s6, 88(sp)
    lw s7, 92(sp)
    lw s8, 96(sp)
    lw s9, 100(sp)
    lw s10, 104(sp)
    lw s11, 108(sp)
    lw t3, 112(sp)
    lw t4, 116(sp)
    lw t5, 120(sp)
    lw t6, 124(sp)

    addi sp, sp, 384
    csrrw sp, mscratch, sp
    mret

# the trap stack: 4 KB, it grows down from trap_stack_top
# trap_stack_top is public so kernel_game.leave can reset mscratch to it

    .bss
    .balign 16
trap_stack:
    .space 4096
trap_stack_top:
