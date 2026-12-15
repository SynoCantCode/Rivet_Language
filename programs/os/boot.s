
.section .data
.balign 4
KERNEL_ADDRESS:
    .word 16777216          # gen_globals: KERNEL_ADDRESS is 4 bytes
.balign 4
KERNEL_ROOM:
    .word 117440512         # gen_globals: KERNEL_ROOM is 4 bytes

.section .text

.globl stop
stop:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   a0, 8(sp)          # gen_function: store the low half of the input why
    sw   a1, 12(sp)         # gen_function: store the high half of the input why
    mv   s1, a2             # gen_function: the input error lives in this register
    la   a0, str_1          # gen_wide_value: the address of the string
    li   a1, 6              # gen_wide_value: how many letters it has
    sw   a0, 20(sp)         # gen_call: keep the low half of input 1
    sw   a1, 24(sp)         # gen_call: keep the high half of input 1
    lw   a0, 20(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 24(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    lw   a0, 8(sp)          # gen_wide_value: load the low half of why
    lw   a1, 12(sp)         # gen_wide_value: load the high half of why
    sw   a0, 28(sp)         # gen_call: keep the low half of input 1
    sw   a1, 32(sp)         # gen_call: keep the high half of input 1
    lw   a0, 28(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 32(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, str_2          # gen_wide_value: the address of the string
    li   a1, 8              # gen_wide_value: how many letters it has
    sw   a0, 36(sp)         # gen_call: keep the low half of input 1
    sw   a1, 40(sp)         # gen_call: keep the high half of input 1
    lw   a0, 36(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 40(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    mv   a0, s1             # gen_value: error from its register
    sw   a0, 44(sp)         # gen_call: keep input 1
    lw   a0, 44(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    call print.nl           # gen_call: the answer comes back in a0
while_3:
    li   a0, 1              # gen_value: true
    beqz a0, endwhile_4     # gen_branch_false: false so jump
    j    while_3            # gen_while: go check again
endwhile_4:
stop_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl main
main:
    addi sp, sp, -240       # gen_function: take the stack chunk
    sw   ra, 236(sp)        # gen_function: save the return address
    la   a0, str_5          # gen_wide_value: the address of the string
    li   a1, 15             # gen_wide_value: how many letters it has
    sw   a0, 0(sp)          # gen_call: keep the low half of input 1
    sw   a1, 4(sp)          # gen_call: keep the high half of input 1
    lw   a0, 0(sp)          # gen_call: the low half of input 1 into a0
    lw   a1, 4(sp)          # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   t0, card_constants.SLOT_SD_BASE# gen_field: the address of card_constants.SLOT_SD_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.SLOT_SD_BASE
    sw   a0, 8(sp)          # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_call: input 1 into a0
    call card.wake_up       # gen_call: the answer comes back in a0
    sw   a0, 12(sp)         # gen_declare: store it in result
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 16(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 16(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_7      # gen_branch_false: jump when != is false
    la   a0, str_8          # gen_wide_value: the address of the string
    li   a1, 7              # gen_wide_value: how many letters it has
    sw   a0, 20(sp)         # gen_call: keep the low half of input 1
    sw   a1, 24(sp)         # gen_call: keep the high half of input 1
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 28(sp)         # gen_call: keep input 2
    lw   a0, 20(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 24(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 28(sp)         # gen_call: input 2 into a2
    call stop               # gen_call: the answer comes back in a0
    j    endif_6            # gen_if: done so skip the other branches
next_7:
endif_6:
    la   t0, fat32_constants.OS_CARD# gen_field: the address of fat32_constants.OS_CARD
    lw   a0, 0(t0)          # gen_field: load fat32_constants.OS_CARD
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    call fat32.start        # gen_call: the answer comes back in a0
    sw   a0, 12(sp)         # gen_assign: store it in result
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 36(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 36(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_10     # gen_branch_false: jump when != is false
    la   a0, str_11         # gen_wide_value: the address of the string
    li   a1, 14             # gen_wide_value: how many letters it has
    sw   a0, 40(sp)         # gen_call: keep the low half of input 1
    sw   a1, 44(sp)         # gen_call: keep the high half of input 1
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 48(sp)         # gen_call: keep input 2
    lw   a0, 40(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 44(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 48(sp)         # gen_call: input 2 into a2
    call stop               # gen_call: the answer comes back in a0
    j    endif_9            # gen_if: done so skip the other branches
next_10:
endif_9:
    li   a0, 0              # gen_value: the number 0
    sw   a0, 52(sp)         # gen_declare: store it in size
    la   t0, fat32_constants.OS_CARD# gen_field: the address of fat32_constants.OS_CARD
    lw   a0, 0(t0)          # gen_field: load fat32_constants.OS_CARD
    sw   a0, 56(sp)         # gen_call: keep input 1
    la   a0, str_12         # gen_wide_value: the address of the string
    li   a1, 10             # gen_wide_value: how many letters it has
    sw   a0, 60(sp)         # gen_call: keep the low half of input 2
    sw   a1, 64(sp)         # gen_call: keep the high half of input 2
    la   a0, KERNEL_ADDRESS # gen_value: the address of KERNEL_ADDRESS
    lw   a0, 0(a0)          # gen_value: load KERNEL_ADDRESS
    sw   a0, 68(sp)         # gen_call: keep input 3
    la   a0, KERNEL_ROOM    # gen_value: the address of KERNEL_ROOM
    lw   a0, 0(a0)          # gen_value: load KERNEL_ROOM
    sw   a0, 72(sp)         # gen_call: keep input 4
    addi a0, sp, 52         # gen_unary: the address of size
    sw   a0, 76(sp)         # gen_call: keep input 5
    lw   a0, 56(sp)         # gen_call: input 1 into a0
    lw   a2, 60(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 64(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 68(sp)         # gen_call: input 3 into a4
    lw   a5, 72(sp)         # gen_call: input 4 into a5
    lw   a6, 76(sp)         # gen_call: input 5 into a6
    call fat32.read         # gen_call: the answer comes back in a0
    sw   a0, 12(sp)         # gen_assign: store it in result
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 80(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 80(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_14     # gen_branch_false: jump when != is false
    la   a0, str_15         # gen_wide_value: the address of the string
    li   a1, 20             # gen_wide_value: how many letters it has
    sw   a0, 84(sp)         # gen_call: keep the low half of input 1
    sw   a1, 88(sp)         # gen_call: keep the high half of input 1
    lw   a0, 12(sp)         # gen_value: load result
    sw   a0, 92(sp)         # gen_call: keep input 2
    lw   a0, 84(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 88(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 92(sp)         # gen_call: input 2 into a2
    call stop               # gen_call: the answer comes back in a0
    j    endif_13           # gen_if: done so skip the other branches
next_14:
endif_13:
    la   a0, str_16         # gen_wide_value: the address of the string
    li   a1, 16             # gen_wide_value: how many letters it has
    sw   a0, 96(sp)         # gen_call: keep the low half of input 1
    sw   a1, 100(sp)        # gen_call: keep the high half of input 1
    lw   a0, 96(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 100(sp)        # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    lw   a0, 52(sp)         # gen_value: load size
    sw   a0, 104(sp)        # gen_call: keep input 1
    lw   a0, 104(sp)        # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    la   a0, str_17         # gen_wide_value: the address of the string
    li   a1, 20             # gen_wide_value: how many letters it has
    sw   a0, 108(sp)        # gen_call: keep the low half of input 1
    sw   a1, 112(sp)        # gen_call: keep the high half of input 1
    lw   a0, 108(sp)        # gen_call: the low half of input 1 into a0
    lw   a1, 112(sp)        # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, KERNEL_ADDRESS # gen_value: the address of KERNEL_ADDRESS
    lw   a0, 0(a0)          # gen_value: load KERNEL_ADDRESS
    sw   a0, 116(sp)        # gen_call: keep input 1
    lw   a0, 116(sp)        # gen_call: input 1 into a0
    call cpu.jump_to        # gen_call: the answer comes back in a0
    li   a0, 0              # gen_value: the number 0
    j    main_end           # gen_return: go to the end of the function
main_end:
    lw   ra, 236(sp)        # gen_function: load the return address back
    addi sp, sp, 240        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.section .data

.section .text

.section .data

.section .text

.section .data
.balign 4
card_constants.SLOT_SD_BASE:
    .word 3892576256        # gen_globals: SLOT_SD_BASE is 4 bytes
.balign 4
card_constants.BREAKOUT_SD_BASE:
    .word 3893166080        # gen_globals: BREAKOUT_SD_BASE is 4 bytes
.balign 4
card_constants.EXPANSION_PINS_BASE:
    .word 3892969472        # gen_globals: EXPANSION_PINS_BASE is 4 bytes
.balign 4
card_constants.DIR_A_REG:
    .word 32                # gen_globals: DIR_A_REG is 4 bytes
.balign 4
card_constants.OWNER_REG:
    .word 48                # gen_globals: OWNER_REG is 4 bytes
.balign 4
card_constants.BREAKOUT_PINS:
    .word 63                # gen_globals: BREAKOUT_PINS is 4 bytes
.balign 4
card_constants.BREAKOUT_OWNS_PINS:
    .word 1                 # gen_globals: BREAKOUT_OWNS_PINS is 4 bytes
.balign 4
card_constants.COMMAND_REG:
    .word 0                 # gen_globals: COMMAND_REG is 4 bytes
.balign 4
card_constants.ARGUMENT_REG:
    .word 4                 # gen_globals: ARGUMENT_REG is 4 bytes
.balign 4
card_constants.STATUS_REG:
    .word 8                 # gen_globals: STATUS_REG is 4 bytes
.balign 4
card_constants.CLOCK_REG:
    .word 12                # gen_globals: CLOCK_REG is 4 bytes
.balign 4
card_constants.RESPONSE_REG:
    .word 16                # gen_globals: RESPONSE_REG is 4 bytes
.balign 4
card_constants.BUS_REG:
    .word 32                # gen_globals: BUS_REG is 4 bytes
.balign 4
card_constants.MORE_REG:
    .word 36                # gen_globals: MORE_REG is 4 bytes
.balign 4
card_constants.BUFFER_REG:
    .word 4096              # gen_globals: BUFFER_REG is 4 bytes
.balign 4
card_constants.SLOW_CLOCK:
    .word 0                 # gen_globals: SLOW_CLOCK is 4 bytes
.balign 4
card_constants.FAST_CLOCK:
    .word 1                 # gen_globals: FAST_CLOCK is 4 bytes
.balign 4
card_constants.FOUR_WIRE_BUS:
    .word 1                 # gen_globals: FOUR_WIRE_BUS is 4 bytes
.balign 4
card_constants.DOUBLE_BUFFER:
    .word 2                 # gen_globals: DOUBLE_BUFFER is 4 bytes
.balign 4
card_constants.BUFFER_1_REG:
    .word 4608              # gen_globals: BUFFER_1_REG is 4 bytes
.balign 4
card_constants.RESET_CMD0:
    .word 0                 # gen_globals: RESET_CMD0 is 4 bytes
.balign 4
card_constants.CHECK_VOLTAGE_CMD8:
    .word 72                # gen_globals: CHECK_VOLTAGE_CMD8 is 4 bytes
.balign 4
card_constants.VOLTAGE_PATTERN:
    .word 426               # gen_globals: VOLTAGE_PATTERN is 4 bytes
.balign 4
card_constants.APP_COMMAND_CMD55:
    .word 119               # gen_globals: APP_COMMAND_CMD55 is 4 bytes
.balign 4
card_constants.READY_CHECK_ACMD41:
    .word 105               # gen_globals: READY_CHECK_ACMD41 is 4 bytes
.balign 4
card_constants.READY_CHECK_ARGUMENT:
    .word 1090486272        # gen_globals: READY_CHECK_ARGUMENT is 4 bytes
.balign 4
card_constants.READY_BIT:
    .word 2147483648        # gen_globals: READY_BIT is 4 bytes
.balign 4
card_constants.READY_TRIES:
    .word 3000              # gen_globals: READY_TRIES is 4 bytes
.balign 4
card_constants.CARD_ID_CMD2:
    .word 130               # gen_globals: CARD_ID_CMD2 is 4 bytes
.balign 4
card_constants.CARD_ADDRESS_CMD3:
    .word 67                # gen_globals: CARD_ADDRESS_CMD3 is 4 bytes
.balign 4
card_constants.SELECT_CMD7:
    .word 71                # gen_globals: SELECT_CMD7 is 4 bytes
.balign 4
card_constants.BUS_WIDTH_ACMD6:
    .word 70                # gen_globals: BUS_WIDTH_ACMD6 is 4 bytes
.balign 4
card_constants.FOUR_WIRES:
    .word 2                 # gen_globals: FOUR_WIRES is 4 bytes
.balign 4
card_constants.READ_BLOCK_CMD17:
    .word 337               # gen_globals: READ_BLOCK_CMD17 is 4 bytes
.balign 4
card_constants.READ_MANY_CMD18:
    .word 850               # gen_globals: READ_MANY_CMD18 is 4 bytes
.balign 4
card_constants.STOP_CMD12:
    .word 76                # gen_globals: STOP_CMD12 is 4 bytes
.balign 4
card_constants.WRITE_BLOCK_CMD24:
    .word 600               # gen_globals: WRITE_BLOCK_CMD24 is 4 bytes
.balign 4
card_constants.BUSY_BIT:
    .word 1                 # gen_globals: BUSY_BIT is 4 bytes
.balign 4
card_constants.NO_ANSWER_BIT:
    .word 2                 # gen_globals: NO_ANSWER_BIT is 4 bytes
.balign 4
card_constants.ANSWER_CRC_BIT:
    .word 4                 # gen_globals: ANSWER_CRC_BIT is 4 bytes
.balign 4
card_constants.NO_DATA_BIT:
    .word 8                 # gen_globals: NO_DATA_BIT is 4 bytes
.balign 4
card_constants.DATA_CRC_BIT:
    .word 16                # gen_globals: DATA_CRC_BIT is 4 bytes
.balign 4
card_constants.REFUSED_BIT:
    .word 32                # gen_globals: REFUSED_BIT is 4 bytes
.balign 4
card_constants.DAT0_BIT:
    .word 64                # gen_globals: DAT0_BIT is 4 bytes
.balign 4
card_constants.BLOCK_READY_BIT:
    .word 2048              # gen_globals: BLOCK_READY_BIT is 4 bytes
.balign 4
card_constants.READY_BUFFER_BIT:
    .word 4096              # gen_globals: READY_BUFFER_BIT is 4 bytes
.balign 4
card_constants.BOTH_READY_BIT:
    .word 8192              # gen_globals: BOTH_READY_BIT is 4 bytes
.balign 4
card_constants.WAIT_TRIES:
    .word 200000            # gen_globals: WAIT_TRIES is 4 bytes
.balign 4
card_constants.TIMED_OUT:
    .word 9                 # gen_globals: TIMED_OUT is 4 bytes
.balign 4
card_constants.NEXT_BLOCK:
    .word 1                 # gen_globals: NEXT_BLOCK is 4 bytes
.balign 4
card_constants.NO_MORE:
    .word 2                 # gen_globals: NO_MORE is 4 bytes
.balign 4
card_constants.BLOCK:
    .word 512               # gen_globals: BLOCK is 4 bytes
.balign 4
card_constants.WORDS:
    .word 128               # gen_globals: WORDS is 4 bytes
.balign 4
card_constants.OK:
    .word 0                 # gen_globals: OK is 4 bytes
.balign 4
card_constants.NO_ANSWER:
    .word 1                 # gen_globals: NO_ANSWER is 4 bytes
.balign 4
card_constants.ANSWER_CRC:
    .word 2                 # gen_globals: ANSWER_CRC is 4 bytes
.balign 4
card_constants.NO_DATA:
    .word 3                 # gen_globals: NO_DATA is 4 bytes
.balign 4
card_constants.DATA_CRC:
    .word 4                 # gen_globals: DATA_CRC is 4 bytes
.balign 4
card_constants.REFUSED:
    .word 5                 # gen_globals: REFUSED is 4 bytes
.balign 4
card_constants.WRONG_VOLTAGE:
    .word 6                 # gen_globals: WRONG_VOLTAGE is 4 bytes
.balign 4
card_constants.NOT_READY:
    .word 7                 # gen_globals: NOT_READY is 4 bytes
.balign 4
card_constants.IRQ_ENABLE_REG:
    .word 40                # gen_globals: IRQ_ENABLE_REG is 4 bytes
.balign 4
card_constants.IRQ_STATUS_REG:
    .word 44                # gen_globals: IRQ_STATUS_REG is 4 bytes
.balign 4
card_constants.IRQ_COMMAND_DONE:
    .word 1                 # gen_globals: IRQ_COMMAND_DONE is 4 bytes
.balign 4
card_constants.IRQ_BLOCK_READY:
    .word 2                 # gen_globals: IRQ_BLOCK_READY is 4 bytes

.section .text

.section .data

.section .text

.globl card.wait_idle
card.wait_idle:
    addi sp, sp, -80        # gen_function: take the stack chunk
    sw   ra, 76(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    mv   s1, a0             # gen_function: the input base lives in this register
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_declare: status lives in this register
while_18:
    la   t0, card_constants.BUSY_BIT# gen_field: the address of card_constants.BUSY_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.BUSY_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, endwhile_19 # gen_branch_false: jump when != is false
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_assign: keep it in status
    j    while_18           # gen_while: go check again
endwhile_19:
card.wait_idle_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   ra, 76(sp)         # gen_function: load the return address back
    addi sp, sp, 80         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.wait_card_free
card.wait_card_free:
    addi sp, sp, -80        # gen_function: take the stack chunk
    sw   ra, 76(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    mv   s1, a0             # gen_function: the input base lives in this register
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_declare: status lives in this register
while_20:
    la   t0, card_constants.DAT0_BIT# gen_field: the address of card_constants.DAT0_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.DAT0_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, endwhile_21 # gen_branch_false: jump when == is false
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_assign: keep it in status
    j    while_20           # gen_while: go check again
endwhile_21:
card.wait_card_free_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   ra, 76(sp)         # gen_function: load the return address back
    addi sp, sp, 80         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.run
card.run:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input base
    sw   a1, 4(sp)          # gen_function: store the input command
    sw   a2, 8(sp)          # gen_function: store the input argument
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 12(sp)         # gen_call: keep input 1
    lw   a0, 12(sp)         # gen_call: input 1 into a0
    call card.wait_idle     # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 16(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.ARGUMENT_REG# gen_field: the address of card_constants.ARGUMENT_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.ARGUMENT_REG
    lw   t0, 16(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 20(sp)         # gen_store: keep the address
    lw   a0, 8(sp)          # gen_value: load argument
    lw   t0, 20(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 24(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.COMMAND_REG# gen_field: the address of card_constants.COMMAND_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.COMMAND_REG
    lw   t0, 24(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 28(sp)         # gen_store: keep the address
    lw   a0, 4(sp)          # gen_value: load command
    lw   t0, 28(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    call card.wait_idle     # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 36(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    lw   t0, 36(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    sw   a0, 40(sp)         # gen_declare: store it in status
    lw   a0, 40(sp)         # gen_value: load status
    sw   a0, 44(sp)         # gen_call: keep input 1
    lw   a0, 44(sp)         # gen_call: input 1 into a0
    call card.check_status  # gen_call: the answer comes back in a0
    j    card.run_end       # gen_return: go to the end of the function
card.run_end:
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.check_status
card.check_status:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input status
    lw   a0, 0(sp)          # gen_value: load status
    sw   a0, 4(sp)          # gen_binary: keep the left side of AND
    la   t0, card_constants.NO_ANSWER_BIT# gen_field: the address of card_constants.NO_ANSWER_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_ANSWER_BIT
    lw   t0, 4(sp)          # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_23     # gen_branch_false: jump when != is false
    la   t0, card_constants.NO_ANSWER# gen_field: the address of card_constants.NO_ANSWER
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_ANSWER
    j    card.check_status_end# gen_return: go to the end of the function
    j    endif_22           # gen_if: done so skip the other branches
next_23:
    lw   a0, 0(sp)          # gen_value: load status
    sw   a0, 8(sp)          # gen_binary: keep the left side of AND
    la   t0, card_constants.ANSWER_CRC_BIT# gen_field: the address of card_constants.ANSWER_CRC_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.ANSWER_CRC_BIT
    lw   t0, 8(sp)          # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_24     # gen_branch_false: jump when != is false
    la   t0, card_constants.ANSWER_CRC# gen_field: the address of card_constants.ANSWER_CRC
    lw   a0, 0(t0)          # gen_field: load card_constants.ANSWER_CRC
    j    card.check_status_end# gen_return: go to the end of the function
    j    endif_22           # gen_if: done so skip the other branches
next_24:
    lw   a0, 0(sp)          # gen_value: load status
    sw   a0, 12(sp)         # gen_binary: keep the left side of AND
    la   t0, card_constants.NO_DATA_BIT# gen_field: the address of card_constants.NO_DATA_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_DATA_BIT
    lw   t0, 12(sp)         # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_25     # gen_branch_false: jump when != is false
    la   t0, card_constants.NO_DATA# gen_field: the address of card_constants.NO_DATA
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_DATA
    j    card.check_status_end# gen_return: go to the end of the function
    j    endif_22           # gen_if: done so skip the other branches
next_25:
    lw   a0, 0(sp)          # gen_value: load status
    sw   a0, 16(sp)         # gen_binary: keep the left side of AND
    la   t0, card_constants.DATA_CRC_BIT# gen_field: the address of card_constants.DATA_CRC_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.DATA_CRC_BIT
    lw   t0, 16(sp)         # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_26     # gen_branch_false: jump when != is false
    la   t0, card_constants.DATA_CRC# gen_field: the address of card_constants.DATA_CRC
    lw   a0, 0(t0)          # gen_field: load card_constants.DATA_CRC
    j    card.check_status_end# gen_return: go to the end of the function
    j    endif_22           # gen_if: done so skip the other branches
next_26:
    lw   a0, 0(sp)          # gen_value: load status
    sw   a0, 20(sp)         # gen_binary: keep the left side of AND
    la   t0, card_constants.REFUSED_BIT# gen_field: the address of card_constants.REFUSED_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.REFUSED_BIT
    lw   t0, 20(sp)         # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_27     # gen_branch_false: jump when != is false
    la   t0, card_constants.REFUSED# gen_field: the address of card_constants.REFUSED
    lw   a0, 0(t0)          # gen_field: load card_constants.REFUSED
    j    card.check_status_end# gen_return: go to the end of the function
    j    endif_22           # gen_if: done so skip the other branches
next_27:
endif_22:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    card.check_status_end# gen_return: go to the end of the function
card.check_status_end:
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.read_block
card.read_block:
    addi sp, sp, -240       # gen_function: take the stack chunk
    sw   ra, 236(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    mv   s1, a0             # gen_function: the input base lives in this register
    mv   s2, a1             # gen_function: the input block lives in this register
    sw   a2, 40(sp)         # gen_function: store the input dest
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 44(sp)         # gen_call: keep input 1
    la   t0, card_constants.READ_BLOCK_CMD17# gen_field: the address of card_constants.READ_BLOCK_CMD17
    lw   a0, 0(t0)          # gen_field: load card_constants.READ_BLOCK_CMD17
    sw   a0, 48(sp)         # gen_call: keep input 2
    mv   a0, s2             # gen_value: block from its register
    sw   a0, 52(sp)         # gen_call: keep input 3
    lw   a0, 44(sp)         # gen_call: input 1 into a0
    lw   a1, 48(sp)         # gen_call: input 2 into a1
    lw   a2, 52(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_29     # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    card.read_block_end# gen_return: go to the end of the function
    j    endif_28           # gen_if: done so skip the other branches
next_29:
endif_28:
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: i lives in this register
for_30:
    la   t0, card_constants.WORDS# gen_field: the address of card_constants.WORDS
    lw   a0, 0(t0)          # gen_field: load card_constants.WORDS
    bge s4, a0, endfor_31   # gen_branch_false: jump when < is false
    li   a0, 4              # gen_value: the number 4
    mul  s5, s4, a0         # gen_binary: left * right
    la   t0, card_constants.BUFFER_REG# gen_field: the address of card_constants.BUFFER_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUFFER_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 68(sp)         # gen_binary: keep the left side of +
    mv   a0, s5             # gen_value: k from its register
    lw   t0, 68(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s6, a0             # gen_declare: word lives in this register
    lw   a0, 40(sp)         # gen_value: load dest
    sw   a0, 76(sp)         # gen_address: keep where item 0 is
    mv   a0, s5             # gen_value: k from its register
    lw   t0, 76(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 80(sp)         # gen_assign_index: keep the address
    mv   a0, s6             # gen_value: word from its register
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 80(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 40(sp)         # gen_value: load dest
    sw   a0, 84(sp)         # gen_address: keep where item 0 is
    addi a0, s5, 1          # gen_register_addi: add straight from the register
    lw   t0, 84(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 88(sp)         # gen_assign_index: keep the address
    li   a0, 8              # gen_value: the number 8
    sra  a0, s6, a0         # gen_binary: move the bits of left down and keep the sign
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 88(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 40(sp)         # gen_value: load dest
    sw   a0, 92(sp)         # gen_address: keep where item 0 is
    addi a0, s5, 2          # gen_register_addi: add straight from the register
    lw   t0, 92(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 96(sp)         # gen_assign_index: keep the address
    li   a0, 16             # gen_value: the number 16
    sra  a0, s6, a0         # gen_binary: move the bits of left down and keep the sign
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 96(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 40(sp)         # gen_value: load dest
    sw   a0, 100(sp)        # gen_address: keep where item 0 is
    addi a0, s5, 3          # gen_register_addi: add straight from the register
    lw   t0, 100(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 104(sp)        # gen_assign_index: keep the address
    li   a0, 24             # gen_value: the number 24
    sra  a0, s6, a0         # gen_binary: move the bits of left down and keep the sign
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 104(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_32:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_30             # gen_for: go check again
endfor_31:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    card.read_block_end# gen_return: go to the end of the function
card.read_block_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   ra, 236(sp)        # gen_function: load the return address back
    addi sp, sp, 240        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.wait_block
card.wait_block:
    addi sp, sp, -144       # gen_function: take the stack chunk
    sw   ra, 140(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    mv   s1, a0             # gen_function: the input base lives in this register
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_declare: status lives in this register
while_33:
    la   t0, card_constants.BLOCK_READY_BIT# gen_field: the address of card_constants.BLOCK_READY_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK_READY_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    beqz a0, skip_35        # gen_binary: left is false so the right side of and is skipped
    la   t0, card_constants.BUSY_BIT# gen_field: the address of card_constants.BUSY_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.BUSY_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
skip_35:
    beqz a0, endwhile_34    # gen_branch_false: false so jump
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_assign: keep it in status
    j    while_33           # gen_while: go check again
endwhile_34:
    mv   a0, s2             # gen_value: status from its register
    sw   a0, 24(sp)         # gen_call: keep input 1
    lw   a0, 24(sp)         # gen_call: input 1 into a0
    call card.check_status  # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    sub  a0, s3, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    beqz a0, skip_38        # gen_binary: left is false so the right side of and is skipped
    la   t0, card_constants.BLOCK_READY_BIT# gen_field: the address of card_constants.BLOCK_READY_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK_READY_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_38:
    beqz a0, next_37        # gen_branch_false: false so jump
    la   t0, card_constants.NO_DATA# gen_field: the address of card_constants.NO_DATA
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_DATA
    j    card.wait_block_end# gen_return: go to the end of the function
    j    endif_36           # gen_if: done so skip the other branches
next_37:
endif_36:
    mv   a0, s3             # gen_value: result from its register
    j    card.wait_block_end# gen_return: go to the end of the function
card.wait_block_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   ra, 140(sp)        # gen_function: load the return address back
    addi sp, sp, 144        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.read_many
card.read_many:
    addi sp, sp, -464       # gen_function: take the stack chunk
    sw   ra, 460(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input base lives in this register
    mv   s2, a1             # gen_function: the input first lives in this register
    mv   s3, a2             # gen_function: the input count lives in this register
    sw   a3, 56(sp)         # gen_function: store the input dest
    call cpu.cache_empty    # gen_call: the answer comes back in a0
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 60(sp)         # gen_call: keep input 1
    lw   a0, 60(sp)         # gen_call: input 1 into a0
    call card.wait_idle     # gen_call: the answer comes back in a0
    la   t0, card_constants.BUS_REG# gen_field: the address of card_constants.BUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s4, a0             # gen_declare: bus lives in this register
    la   t0, card_constants.BUS_REG# gen_field: the address of card_constants.BUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 68(sp)         # gen_store: keep the address
    la   t0, card_constants.DOUBLE_BUFFER# gen_field: the address of card_constants.DOUBLE_BUFFER
    lw   a0, 0(t0)          # gen_field: load card_constants.DOUBLE_BUFFER
    or   a0, s4, a0         # gen_binary: keep the bits that are 1 in either
    lw   t0, 68(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    la   t0, card_constants.ARGUMENT_REG# gen_field: the address of card_constants.ARGUMENT_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.ARGUMENT_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 72(sp)         # gen_store: keep the address
    mv   a0, s2             # gen_value: first from its register
    lw   t0, 72(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    la   t0, card_constants.COMMAND_REG# gen_field: the address of card_constants.COMMAND_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.COMMAND_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 76(sp)         # gen_store: keep the address
    la   t0, card_constants.READ_MANY_CMD18# gen_field: the address of card_constants.READ_MANY_CMD18
    lw   a0, 0(t0)          # gen_field: load card_constants.READ_MANY_CMD18
    lw   t0, 76(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    mv   s5, a0             # gen_declare: result lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: i lives in this register
while_39:
    slt  a0, s6, s3         # gen_binary: 1 if left < right
    beqz a0, skip_41        # gen_binary: left is false so the right side of and is skipped
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    sub  a0, s5, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_41:
    beqz a0, endwhile_40    # gen_branch_false: false so jump
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 88(sp)         # gen_call: keep input 1
    lw   a0, 88(sp)         # gen_call: input 1 into a0
    call card.wait_block    # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    bne s5, a0, next_43     # gen_branch_false: jump when == is false
    lw   a0, 56(sp)         # gen_value: load dest
    sw   a0, 92(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    mul  a0, s6, a0         # gen_binary: left * right
    lw   t0, 92(sp)         # gen_binary: get the left side of + back
    add  s7, t0, a0         # gen_binary: left + right
    la   t0, card_constants.BUFFER_REG# gen_field: the address of card_constants.BUFFER_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUFFER_REG
    add  s8, s1, a0         # gen_binary: left + right
    la   t0, card_constants.STATUS_REG# gen_field: the address of card_constants.STATUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.STATUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s9, a0             # gen_declare: status lives in this register
    la   t0, card_constants.READY_BUFFER_BIT# gen_field: the address of card_constants.READY_BUFFER_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.READY_BUFFER_BIT
    and  a0, s9, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_45     # gen_branch_false: jump when != is false
    la   t0, card_constants.BUFFER_1_REG# gen_field: the address of card_constants.BUFFER_1_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUFFER_1_REG
    add  s8, s1, a0         # gen_binary: left + right
    j    endif_44           # gen_if: done so skip the other branches
next_45:
endif_44:
    mv   a0, s8             # gen_value: buffer from its register
    sw   a0, 108(sp)        # gen_call: keep input 1
    mv   a0, s7             # gen_value: spot from its register
    sw   a0, 112(sp)        # gen_call: keep input 2
    la   t0, card_constants.WORDS# gen_field: the address of card_constants.WORDS
    lw   a0, 0(t0)          # gen_field: load card_constants.WORDS
    sw   a0, 116(sp)        # gen_call: keep input 3
    lw   a0, 108(sp)        # gen_call: input 1 into a0
    lw   a1, 112(sp)        # gen_call: input 2 into a1
    lw   a2, 116(sp)        # gen_call: input 3 into a2
    call dma.copy_words     # gen_call: the answer comes back in a0
    call dma.wait_done      # gen_call: the answer comes back in a0
    sw   a0, 120(sp)        # gen_binary: keep the left side of !=
    la   t0, dma_constants.OK# gen_field: the address of dma_constants.OK
    lw   a0, 0(t0)          # gen_field: load dma_constants.OK
    lw   t0, 120(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_47     # gen_branch_false: jump when != is false
    la   t0, card_constants.NO_DATA# gen_field: the address of card_constants.NO_DATA
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_DATA
    mv   s5, a0             # gen_assign: keep it in result
    j    endif_46           # gen_if: done so skip the other branches
next_47:
endif_46:
    j    endif_42           # gen_if: done so skip the other branches
next_43:
endif_42:
    addi a0, s3, -1         # gen_register_addi: add straight from the register
    sub  a0, s6, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    bnez a0, skip_50        # gen_binary: left is true so the right side of or is skipped
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    sub  a0, s5, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
skip_50:
    beqz a0, next_49        # gen_branch_false: false so jump
    la   t0, card_constants.MORE_REG# gen_field: the address of card_constants.MORE_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.MORE_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 124(sp)        # gen_store: keep the address
    la   t0, card_constants.NO_MORE# gen_field: the address of card_constants.NO_MORE
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_MORE
    lw   t0, 124(sp)        # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    j    endif_48           # gen_if: done so skip the other branches
next_49:
    la   t0, card_constants.MORE_REG# gen_field: the address of card_constants.MORE_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.MORE_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 128(sp)        # gen_store: keep the address
    la   t0, card_constants.NEXT_BLOCK# gen_field: the address of card_constants.NEXT_BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.NEXT_BLOCK
    lw   t0, 128(sp)        # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
endif_48:
    addi s6, s6, 1          # gen_register_addi: add straight from the register
    j    while_39           # gen_while: go check again
endwhile_40:
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 132(sp)        # gen_call: keep input 1
    la   t0, card_constants.STOP_CMD12# gen_field: the address of card_constants.STOP_CMD12
    lw   a0, 0(t0)          # gen_field: load card_constants.STOP_CMD12
    sw   a0, 136(sp)        # gen_call: keep input 2
    li   a0, 0              # gen_value: the number 0
    sw   a0, 140(sp)        # gen_call: keep input 3
    lw   a0, 132(sp)        # gen_call: input 1 into a0
    lw   a1, 136(sp)        # gen_call: input 2 into a1
    lw   a2, 140(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    mv   s7, a0             # gen_declare: stopped lives in this register
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 148(sp)        # gen_call: keep input 1
    lw   a0, 148(sp)        # gen_call: input 1 into a0
    call card.wait_card_free# gen_call: the answer comes back in a0
    la   t0, card_constants.BUS_REG# gen_field: the address of card_constants.BUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUS_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 152(sp)        # gen_store: keep the address
    mv   a0, s4             # gen_value: bus from its register
    lw   t0, 152(sp)        # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    bne s5, a0, next_52     # gen_branch_false: jump when == is false
    mv   a0, s7             # gen_value: stopped from its register
    mv   s5, a0             # gen_assign: keep it in result
    j    endif_51           # gen_if: done so skip the other branches
next_52:
endif_51:
    mv   a0, s5             # gen_value: result from its register
    j    card.read_many_end # gen_return: go to the end of the function
card.read_many_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 460(sp)        # gen_function: load the return address back
    addi sp, sp, 464        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.write_block
card.write_block:
    addi sp, sp, -256       # gen_function: take the stack chunk
    sw   ra, 252(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    mv   s1, a0             # gen_function: the input base lives in this register
    mv   s2, a1             # gen_function: the input block lives in this register
    sw   a2, 36(sp)         # gen_function: store the input src
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 40(sp)         # gen_call: keep input 1
    lw   a0, 40(sp)         # gen_call: input 1 into a0
    call card.wait_idle     # gen_call: the answer comes back in a0
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_declare: i lives in this register
for_53:
    la   t0, card_constants.WORDS# gen_field: the address of card_constants.WORDS
    lw   a0, 0(t0)          # gen_field: load card_constants.WORDS
    bge s3, a0, endfor_54   # gen_branch_false: jump when < is false
    li   a0, 4              # gen_value: the number 4
    mul  s4, s3, a0         # gen_binary: left * right
    lw   a0, 36(sp)         # gen_value: load src
    sw   a0, 52(sp)         # gen_address: keep where item 0 is
    mv   a0, s4             # gen_value: k from its register
    lw   t0, 52(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s5, a0             # gen_declare: word lives in this register
    lw   a0, 36(sp)         # gen_value: load src
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    addi a0, s4, 1          # gen_register_addi: add straight from the register
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 8              # gen_value: the number 8
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    or   s5, s5, a0         # gen_binary: keep the bits that are 1 in either
    lw   a0, 36(sp)         # gen_value: load src
    sw   a0, 64(sp)         # gen_address: keep where item 0 is
    addi a0, s4, 2          # gen_register_addi: add straight from the register
    lw   t0, 64(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 16             # gen_value: the number 16
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    or   s5, s5, a0         # gen_binary: keep the bits that are 1 in either
    lw   a0, 36(sp)         # gen_value: load src
    sw   a0, 68(sp)         # gen_address: keep where item 0 is
    addi a0, s4, 3          # gen_register_addi: add straight from the register
    lw   t0, 68(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 24             # gen_value: the number 24
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    or   s5, s5, a0         # gen_binary: keep the bits that are 1 in either
    la   t0, card_constants.BUFFER_REG# gen_field: the address of card_constants.BUFFER_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUFFER_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 72(sp)         # gen_binary: keep the left side of +
    mv   a0, s4             # gen_value: k from its register
    lw   t0, 72(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 76(sp)         # gen_store: keep the address
    mv   a0, s5             # gen_value: word from its register
    lw   t0, 76(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
step_55:
    addi s3, s3, 1          # gen_register_addi: add straight from the register
    j    for_53             # gen_for: go check again
endfor_54:
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 80(sp)         # gen_call: keep input 1
    la   t0, card_constants.WRITE_BLOCK_CMD24# gen_field: the address of card_constants.WRITE_BLOCK_CMD24
    lw   a0, 0(t0)          # gen_field: load card_constants.WRITE_BLOCK_CMD24
    sw   a0, 84(sp)         # gen_call: keep input 2
    mv   a0, s2             # gen_value: block from its register
    sw   a0, 88(sp)         # gen_call: keep input 3
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    lw   a1, 84(sp)         # gen_call: input 2 into a1
    lw   a2, 88(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    j    card.write_block_end# gen_return: go to the end of the function
card.write_block_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   ra, 252(sp)        # gen_function: load the return address back
    addi sp, sp, 256        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.wake_up
card.wake_up:
    addi sp, sp, -528       # gen_function: take the stack chunk
    sw   ra, 524(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input base
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 4(sp)          # gen_binary: keep the left side of ==
    la   t0, card_constants.BREAKOUT_SD_BASE# gen_field: the address of card_constants.BREAKOUT_SD_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.BREAKOUT_SD_BASE
    lw   t0, 4(sp)          # gen_binary: get the left side of == back
    bne t0, a0, next_57     # gen_branch_false: jump when == is false
    la   t0, card_constants.EXPANSION_PINS_BASE# gen_field: the address of card_constants.EXPANSION_PINS_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.EXPANSION_PINS_BASE
    sw   a0, 8(sp)          # gen_declare: store it in pins
    lw   a0, 8(sp)          # gen_value: load pins
    sw   a0, 12(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.DIR_A_REG# gen_field: the address of card_constants.DIR_A_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.DIR_A_REG
    lw   t0, 12(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    sw   a0, 16(sp)         # gen_declare: store it in directions
    lw   a0, 8(sp)          # gen_value: load pins
    sw   a0, 20(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.DIR_A_REG# gen_field: the address of card_constants.DIR_A_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.DIR_A_REG
    lw   t0, 20(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 24(sp)         # gen_store: keep the address
    lw   a0, 16(sp)         # gen_value: load directions
    sw   a0, 28(sp)         # gen_binary: keep the left side of AND
    la   t0, card_constants.BREAKOUT_PINS# gen_field: the address of card_constants.BREAKOUT_PINS
    lw   a0, 0(t0)          # gen_field: load card_constants.BREAKOUT_PINS
    sw   a0, 32(sp)         # gen_binary: keep the left side of XOR
    li   a0, 1              # gen_value: the number 1
    neg  a0, a0             # gen_unary: flip the sign
    lw   t0, 32(sp)         # gen_binary: get the left side of XOR back
    xor  a0, t0, a0         # gen_binary: keep the bits that are different
    lw   t0, 28(sp)         # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    lw   t0, 24(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 8(sp)          # gen_value: load pins
    sw   a0, 36(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.OWNER_REG# gen_field: the address of card_constants.OWNER_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.OWNER_REG
    lw   t0, 36(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    sw   a0, 40(sp)         # gen_declare: store it in owner
    lw   a0, 8(sp)          # gen_value: load pins
    sw   a0, 44(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.OWNER_REG# gen_field: the address of card_constants.OWNER_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.OWNER_REG
    lw   t0, 44(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 48(sp)         # gen_store: keep the address
    lw   a0, 40(sp)         # gen_value: load owner
    sw   a0, 52(sp)         # gen_binary: keep the left side of OR
    la   t0, card_constants.BREAKOUT_OWNS_PINS# gen_field: the address of card_constants.BREAKOUT_OWNS_PINS
    lw   a0, 0(t0)          # gen_field: load card_constants.BREAKOUT_OWNS_PINS
    lw   t0, 52(sp)         # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    lw   t0, 48(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    j    endif_56           # gen_if: done so skip the other branches
next_57:
endif_56:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 56(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.CLOCK_REG# gen_field: the address of card_constants.CLOCK_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.CLOCK_REG
    lw   t0, 56(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 60(sp)         # gen_store: keep the address
    la   t0, card_constants.SLOW_CLOCK# gen_field: the address of card_constants.SLOW_CLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.SLOW_CLOCK
    lw   t0, 60(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    li   a0, 20             # gen_value: the number 20
    sw   a0, 64(sp)         # gen_call: keep input 1
    lw   a0, 64(sp)         # gen_call: input 1 into a0
    call time.wait_ms       # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 68(sp)         # gen_call: keep input 1
    la   t0, card_constants.RESET_CMD0# gen_field: the address of card_constants.RESET_CMD0
    lw   a0, 0(t0)          # gen_field: load card_constants.RESET_CMD0
    sw   a0, 72(sp)         # gen_call: keep input 2
    li   a0, 0              # gen_value: the number 0
    sw   a0, 76(sp)         # gen_call: keep input 3
    lw   a0, 68(sp)         # gen_call: input 1 into a0
    lw   a1, 72(sp)         # gen_call: input 2 into a1
    lw   a2, 76(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    li   a0, 1              # gen_value: the number 1
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    call time.wait_ms       # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 84(sp)         # gen_call: keep input 1
    la   t0, card_constants.CHECK_VOLTAGE_CMD8# gen_field: the address of card_constants.CHECK_VOLTAGE_CMD8
    lw   a0, 0(t0)          # gen_field: load card_constants.CHECK_VOLTAGE_CMD8
    sw   a0, 88(sp)         # gen_call: keep input 2
    la   t0, card_constants.VOLTAGE_PATTERN# gen_field: the address of card_constants.VOLTAGE_PATTERN
    lw   a0, 0(t0)          # gen_field: load card_constants.VOLTAGE_PATTERN
    sw   a0, 92(sp)         # gen_call: keep input 3
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    lw   a1, 88(sp)         # gen_call: input 2 into a1
    lw   a2, 92(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_declare: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 100(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 100(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_59     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_58           # gen_if: done so skip the other branches
next_59:
endif_58:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 104(sp)        # gen_binary: keep the left side of +
    la   t0, card_constants.RESPONSE_REG# gen_field: the address of card_constants.RESPONSE_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.RESPONSE_REG
    lw   t0, 104(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    sw   a0, 108(sp)        # gen_declare: store it in echo
    lw   a0, 108(sp)        # gen_value: load echo
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 4095           # gen_value: the number 0xFFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 112(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.VOLTAGE_PATTERN# gen_field: the address of card_constants.VOLTAGE_PATTERN
    lw   a0, 0(t0)          # gen_field: load card_constants.VOLTAGE_PATTERN
    lw   t0, 112(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_61     # gen_branch_false: jump when != is false
    la   t0, card_constants.WRONG_VOLTAGE# gen_field: the address of card_constants.WRONG_VOLTAGE
    lw   a0, 0(t0)          # gen_field: load card_constants.WRONG_VOLTAGE
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_60           # gen_if: done so skip the other branches
next_61:
endif_60:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 116(sp)        # gen_call: keep input 1
    lw   a0, 116(sp)        # gen_call: input 1 into a0
    call card.ask_until_ready# gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_assign: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 120(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 120(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_63     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_62           # gen_if: done so skip the other branches
next_63:
endif_62:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 124(sp)        # gen_call: keep input 1
    la   t0, card_constants.CARD_ID_CMD2# gen_field: the address of card_constants.CARD_ID_CMD2
    lw   a0, 0(t0)          # gen_field: load card_constants.CARD_ID_CMD2
    sw   a0, 128(sp)        # gen_call: keep input 2
    li   a0, 0              # gen_value: the number 0
    sw   a0, 132(sp)        # gen_call: keep input 3
    lw   a0, 124(sp)        # gen_call: input 1 into a0
    lw   a1, 128(sp)        # gen_call: input 2 into a1
    lw   a2, 132(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_assign: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 136(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 136(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_65     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_64           # gen_if: done so skip the other branches
next_65:
endif_64:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 140(sp)        # gen_call: keep input 1
    la   t0, card_constants.CARD_ADDRESS_CMD3# gen_field: the address of card_constants.CARD_ADDRESS_CMD3
    lw   a0, 0(t0)          # gen_field: load card_constants.CARD_ADDRESS_CMD3
    sw   a0, 144(sp)        # gen_call: keep input 2
    li   a0, 0              # gen_value: the number 0
    sw   a0, 148(sp)        # gen_call: keep input 3
    lw   a0, 140(sp)        # gen_call: input 1 into a0
    lw   a1, 144(sp)        # gen_call: input 2 into a1
    lw   a2, 148(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_assign: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 152(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 152(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_67     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_66           # gen_if: done so skip the other branches
next_67:
endif_66:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 156(sp)        # gen_binary: keep the left side of +
    la   t0, card_constants.RESPONSE_REG# gen_field: the address of card_constants.RESPONSE_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.RESPONSE_REG
    lw   t0, 156(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    sw   a0, 160(sp)        # gen_declare: store it in reply
    lw   a0, 160(sp)        # gen_value: load reply
    mv   t0, a0             # gen_binary: keep the left side of SHR in t0
    li   a0, 16             # gen_value: the number 16
    sra  a0, t0, a0         # gen_binary: move the bits of left down and keep the sign
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 16             # gen_value: the number 16
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    sw   a0, 164(sp)        # gen_declare: store it in card_address
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 168(sp)        # gen_call: keep input 1
    la   t0, card_constants.SELECT_CMD7# gen_field: the address of card_constants.SELECT_CMD7
    lw   a0, 0(t0)          # gen_field: load card_constants.SELECT_CMD7
    sw   a0, 172(sp)        # gen_call: keep input 2
    lw   a0, 164(sp)        # gen_value: load card_address
    sw   a0, 176(sp)        # gen_call: keep input 3
    lw   a0, 168(sp)        # gen_call: input 1 into a0
    lw   a1, 172(sp)        # gen_call: input 2 into a1
    lw   a2, 176(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_assign: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 180(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 180(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_69     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_68           # gen_if: done so skip the other branches
next_69:
endif_68:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 184(sp)        # gen_call: keep input 1
    lw   a0, 184(sp)        # gen_call: input 1 into a0
    call card.wait_card_free# gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 188(sp)        # gen_binary: keep the left side of +
    la   t0, card_constants.CLOCK_REG# gen_field: the address of card_constants.CLOCK_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.CLOCK_REG
    lw   t0, 188(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 192(sp)        # gen_store: keep the address
    la   t0, card_constants.FAST_CLOCK# gen_field: the address of card_constants.FAST_CLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.FAST_CLOCK
    lw   t0, 192(sp)        # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 196(sp)        # gen_binary: keep the left side of ==
    la   t0, card_constants.BREAKOUT_SD_BASE# gen_field: the address of card_constants.BREAKOUT_SD_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.BREAKOUT_SD_BASE
    lw   t0, 196(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_71     # gen_branch_false: jump when == is false
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 200(sp)        # gen_call: keep input 1
    la   t0, card_constants.APP_COMMAND_CMD55# gen_field: the address of card_constants.APP_COMMAND_CMD55
    lw   a0, 0(t0)          # gen_field: load card_constants.APP_COMMAND_CMD55
    sw   a0, 204(sp)        # gen_call: keep input 2
    lw   a0, 164(sp)        # gen_value: load card_address
    sw   a0, 208(sp)        # gen_call: keep input 3
    lw   a0, 200(sp)        # gen_call: input 1 into a0
    lw   a1, 204(sp)        # gen_call: input 2 into a1
    lw   a2, 208(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 212(sp)        # gen_call: keep input 1
    la   t0, card_constants.BUS_WIDTH_ACMD6# gen_field: the address of card_constants.BUS_WIDTH_ACMD6
    lw   a0, 0(t0)          # gen_field: load card_constants.BUS_WIDTH_ACMD6
    sw   a0, 216(sp)        # gen_call: keep input 2
    la   t0, card_constants.FOUR_WIRES# gen_field: the address of card_constants.FOUR_WIRES
    lw   a0, 0(t0)          # gen_field: load card_constants.FOUR_WIRES
    sw   a0, 220(sp)        # gen_call: keep input 3
    lw   a0, 212(sp)        # gen_call: input 1 into a0
    lw   a1, 216(sp)        # gen_call: input 2 into a1
    lw   a2, 220(sp)        # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    sw   a0, 96(sp)         # gen_assign: store it in result
    lw   a0, 96(sp)         # gen_value: load result
    sw   a0, 224(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 224(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_73     # gen_branch_false: jump when != is false
    lw   a0, 96(sp)         # gen_value: load result
    j    card.wake_up_end   # gen_return: go to the end of the function
    j    endif_72           # gen_if: done so skip the other branches
next_73:
endif_72:
    lw   a0, 0(sp)          # gen_value: load base
    sw   a0, 228(sp)        # gen_binary: keep the left side of +
    la   t0, card_constants.BUS_REG# gen_field: the address of card_constants.BUS_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.BUS_REG
    lw   t0, 228(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 232(sp)        # gen_store: keep the address
    la   t0, card_constants.FOUR_WIRE_BUS# gen_field: the address of card_constants.FOUR_WIRE_BUS
    lw   a0, 0(t0)          # gen_field: load card_constants.FOUR_WIRE_BUS
    lw   t0, 232(sp)        # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    j    endif_70           # gen_if: done so skip the other branches
next_71:
endif_70:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    card.wake_up_end   # gen_return: go to the end of the function
card.wake_up_end:
    lw   ra, 524(sp)        # gen_function: load the return address back
    addi sp, sp, 528        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl card.ask_until_ready
card.ask_until_ready:
    addi sp, sp, -160       # gen_function: take the stack chunk
    sw   ra, 156(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    mv   s1, a0             # gen_function: the input base lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s2, a0             # gen_declare: answer lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_declare: tries lives in this register
while_74:
    la   t0, card_constants.READY_BIT# gen_field: the address of card_constants.READY_BIT
    lw   a0, 0(t0)          # gen_field: load card_constants.READY_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, endwhile_75 # gen_branch_false: jump when == is false
    addi s3, s3, 1          # gen_register_addi: add straight from the register
    la   t0, card_constants.READY_TRIES# gen_field: the address of card_constants.READY_TRIES
    lw   a0, 0(t0)          # gen_field: load card_constants.READY_TRIES
    bge a0, s3, next_77     # gen_branch_false: jump when > is false
    la   t0, card_constants.NOT_READY# gen_field: the address of card_constants.NOT_READY
    lw   a0, 0(t0)          # gen_field: load card_constants.NOT_READY
    j    card.ask_until_ready_end# gen_return: go to the end of the function
    j    endif_76           # gen_if: done so skip the other branches
next_77:
endif_76:
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 32(sp)         # gen_call: keep input 1
    la   t0, card_constants.APP_COMMAND_CMD55# gen_field: the address of card_constants.APP_COMMAND_CMD55
    lw   a0, 0(t0)          # gen_field: load card_constants.APP_COMMAND_CMD55
    sw   a0, 36(sp)         # gen_call: keep input 2
    li   a0, 0              # gen_value: the number 0
    sw   a0, 40(sp)         # gen_call: keep input 3
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    lw   a1, 36(sp)         # gen_call: input 2 into a1
    lw   a2, 40(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    mv   a0, s1             # gen_value: base from its register
    sw   a0, 44(sp)         # gen_call: keep input 1
    la   t0, card_constants.READY_CHECK_ACMD41# gen_field: the address of card_constants.READY_CHECK_ACMD41
    lw   a0, 0(t0)          # gen_field: load card_constants.READY_CHECK_ACMD41
    sw   a0, 48(sp)         # gen_call: keep input 2
    la   t0, card_constants.READY_CHECK_ARGUMENT# gen_field: the address of card_constants.READY_CHECK_ARGUMENT
    lw   a0, 0(t0)          # gen_field: load card_constants.READY_CHECK_ARGUMENT
    sw   a0, 52(sp)         # gen_call: keep input 3
    lw   a0, 44(sp)         # gen_call: input 1 into a0
    lw   a1, 48(sp)         # gen_call: input 2 into a1
    lw   a2, 52(sp)         # gen_call: input 3 into a2
    call card.run           # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: result lives in this register
    la   t0, card_constants.NO_ANSWER# gen_field: the address of card_constants.NO_ANSWER
    lw   a0, 0(t0)          # gen_field: load card_constants.NO_ANSWER
    bne s4, a0, next_79     # gen_branch_false: jump when == is false
    mv   a0, s4             # gen_value: result from its register
    j    card.ask_until_ready_end# gen_return: go to the end of the function
    j    endif_78           # gen_if: done so skip the other branches
next_79:
endif_78:
    la   t0, card_constants.RESPONSE_REG# gen_field: the address of card_constants.RESPONSE_REG
    lw   a0, 0(t0)          # gen_field: load card_constants.RESPONSE_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_assign: keep it in answer
    j    while_74           # gen_while: go check again
endwhile_75:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    card.ask_until_ready_end# gen_return: go to the end of the function
card.ask_until_ready_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   ra, 156(sp)        # gen_function: load the return address back
    addi sp, sp, 160        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.section .data

.section .text

.globl time.wait_ms
time.wait_ms:
    addi sp, sp, -80        # gen_function: take the stack chunk
    sw   ra, 76(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    mv   s1, a0             # gen_function: the input ms lives in this register
    call clock.timer_now    # gen_call: the answer comes back in a0
    sw   a0, 12(sp)         # gen_wide_binary: keep the low half of the left side of +
    sw   a1, 16(sp)         # gen_wide_binary: keep the high half of the left side of +
    mv   a0, s1             # gen_value: ms from its register
    srai a1, a0, 31         # gen_cast: the high half is copies of the sign
    sw   a0, 20(sp)         # gen_wide_binary: keep the low half of the left side of *
    sw   a1, 24(sp)         # gen_wide_binary: keep the high half of the left side of *
    call clock.ticks_per_ms # gen_call: the answer comes back in a0
    srai a1, a0, 31         # gen_cast: the high half is copies of the sign
    lw   t0, 20(sp)         # gen_wide_binary: the low half of the left side back
    lw   t1, 24(sp)         # gen_wide_binary: the high half of the left side back
    mul  t2, t1, a0         # gen_wide_binary: left high * right low
    mul  t3, t0, a1         # gen_wide_binary: left low * right high
    add  t2, t2, t3         # gen_wide_binary: add those two
    mulhu t3, t0, a0        # gen_wide_binary: what left low * right low spills over
    add  t2, t2, t3         # gen_wide_binary: add that too
    mul  a0, t0, a0         # gen_wide_binary: the low half is left low * right low
    mv   a1, t2             # gen_wide_binary: the high half
    lw   t0, 12(sp)         # gen_wide_binary: the low half of the left side back
    lw   t1, 16(sp)         # gen_wide_binary: the high half of the left side back
    add  a0, t0, a0         # gen_wide_binary: add the low halves
    sltu t2, a0, t0         # gen_wide_binary: 1 if the low halves carried
    add  a1, t1, a1         # gen_wide_binary: add the high halves
    add  a1, a1, t2         # gen_wide_binary: add the carry
    sw   a0, 32(sp)         # gen_declare: store the low half of end
    sw   a1, 36(sp)         # gen_declare: store the high half of end
while_80:
    call clock.timer_now    # gen_call: the answer comes back in a0
    sw   a0, 40(sp)         # gen_wide_compare: keep the low half of the left side of <
    sw   a1, 44(sp)         # gen_wide_compare: keep the high half of the left side of <
    lw   a0, 32(sp)         # gen_wide_value: load the low half of end
    lw   a1, 36(sp)         # gen_wide_value: load the high half of end
    lw   t0, 40(sp)         # gen_wide_compare: the low half of the left side back
    lw   t1, 44(sp)         # gen_wide_compare: the high half of the left side back
    slt  t2, t1, a1         # gen_wide_compare: 1 if left high < right high
    sub  t3, t1, a1         # gen_wide_compare: 0 if the high halves are equal
    seqz t3, t3             # gen_wide_compare: 1 if the high halves are equal
    sltu t4, t0, a0         # gen_wide_compare: 1 if left low < right low
    and  t3, t3, t4         # gen_wide_compare: 1 if the highs are equal and left low < right low
    or   a0, t2, t3         # gen_wide_compare: 1 if left < right
    beqz a0, endwhile_81    # gen_branch_false: false so jump
    j    while_80           # gen_while: go check again
endwhile_81:
time.wait_ms_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   ra, 76(sp)         # gen_function: load the return address back
    addi sp, sp, 80         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.section .data

.section .text

.section .data

.section .text

.globl dma.copy_words
dma.copy_words:
    addi sp, sp, -176       # gen_function: take the stack chunk
    sw   ra, 172(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input source
    sw   a1, 4(sp)          # gen_function: store the input dest
    sw   a2, 8(sp)          # gen_function: store the input count
    la   t0, dma_constants.DMA_BASE# gen_field: the address of dma_constants.DMA_BASE
    lw   a0, 0(t0)          # gen_field: load dma_constants.DMA_BASE
    sw   a0, 12(sp)         # gen_declare: store it in base
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 16(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.FLAGS_REG# gen_field: the address of dma_constants.FLAGS_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.FLAGS_REG
    lw   t0, 16(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 20(sp)         # gen_store: keep the address
    la   t0, dma_constants.FINISHED_BITS# gen_field: the address of dma_constants.FINISHED_BITS
    lw   a0, 0(t0)          # gen_field: load dma_constants.FINISHED_BITS
    lw   t0, 20(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 24(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.SOURCE_REG# gen_field: the address of dma_constants.SOURCE_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.SOURCE_REG
    lw   t0, 24(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 28(sp)         # gen_store: keep the address
    lw   a0, 0(sp)          # gen_value: load source
    lw   t0, 28(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 32(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.SOURCE_HIGH_REG# gen_field: the address of dma_constants.SOURCE_HIGH_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.SOURCE_HIGH_REG
    lw   t0, 32(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 36(sp)         # gen_store: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 36(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 40(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.DEST_REG# gen_field: the address of dma_constants.DEST_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.DEST_REG
    lw   t0, 40(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 44(sp)         # gen_store: keep the address
    lw   a0, 4(sp)          # gen_value: load dest
    lw   t0, 44(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 48(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.DEST_HIGH_REG# gen_field: the address of dma_constants.DEST_HIGH_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.DEST_HIGH_REG
    lw   t0, 48(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 52(sp)         # gen_store: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 52(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 56(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.CHAIN_REG# gen_field: the address of dma_constants.CHAIN_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.CHAIN_REG
    lw   t0, 56(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 60(sp)         # gen_store: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 60(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 64(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.CHAIN_HIGH_REG# gen_field: the address of dma_constants.CHAIN_HIGH_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.CHAIN_HIGH_REG
    lw   t0, 64(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 68(sp)         # gen_store: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 68(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 72(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.SIZE_REG# gen_field: the address of dma_constants.SIZE_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.SIZE_REG
    lw   t0, 72(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 76(sp)         # gen_store: keep the address
    lw   a0, 8(sp)          # gen_value: load count
    lw   t0, 76(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    lw   a0, 8(sp)          # gen_value: load count
    sw   a0, 80(sp)         # gen_binary: keep the left side of %
    la   t0, dma_constants.BURST# gen_field: the address of dma_constants.BURST
    lw   a0, 0(t0)          # gen_field: load dma_constants.BURST
    lw   t0, 80(sp)         # gen_binary: get the left side of % back
    rem  a0, t0, a0         # gen_binary: what is left over after left / right
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, next_83     # gen_branch_false: jump when == is false
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 84(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.CONTROL_REG# gen_field: the address of dma_constants.CONTROL_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.CONTROL_REG
    lw   t0, 84(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 88(sp)         # gen_store: keep the address
    la   t0, dma_constants.BURST_COPY# gen_field: the address of dma_constants.BURST_COPY
    lw   a0, 0(t0)          # gen_field: load dma_constants.BURST_COPY
    lw   t0, 88(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    j    endif_82           # gen_if: done so skip the other branches
next_83:
    lw   a0, 12(sp)         # gen_value: load base
    sw   a0, 92(sp)         # gen_binary: keep the left side of +
    la   t0, dma_constants.CONTROL_REG# gen_field: the address of dma_constants.CONTROL_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.CONTROL_REG
    lw   t0, 92(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 96(sp)         # gen_store: keep the address
    la   t0, dma_constants.WORD_COPY# gen_field: the address of dma_constants.WORD_COPY
    lw   a0, 0(t0)          # gen_field: load dma_constants.WORD_COPY
    lw   t0, 96(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
endif_82:
dma.copy_words_end:
    lw   ra, 172(sp)        # gen_function: load the return address back
    addi sp, sp, 176        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl dma.wait_done
dma.wait_done:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    la   t0, dma_constants.DMA_BASE# gen_field: the address of dma_constants.DMA_BASE
    lw   a0, 0(t0)          # gen_field: load dma_constants.DMA_BASE
    mv   s1, a0             # gen_declare: base lives in this register
    la   t0, dma_constants.FLAGS_REG# gen_field: the address of dma_constants.FLAGS_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.FLAGS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_declare: flags lives in this register
while_84:
    la   t0, dma_constants.FINISHED_BITS# gen_field: the address of dma_constants.FINISHED_BITS
    lw   a0, 0(t0)          # gen_field: load dma_constants.FINISHED_BITS
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, endwhile_85 # gen_branch_false: jump when == is false
    la   t0, dma_constants.FLAGS_REG# gen_field: the address of dma_constants.FLAGS_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.FLAGS_REG
    add  a0, s1, a0         # gen_binary: left + right
    lw   a0, 0(a0)          # gen_load: load from the address
    mv   s2, a0             # gen_assign: keep it in flags
    j    while_84           # gen_while: go check again
endwhile_85:
    la   t0, dma_constants.FLAGS_REG# gen_field: the address of dma_constants.FLAGS_REG
    lw   a0, 0(t0)          # gen_field: load dma_constants.FLAGS_REG
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 16(sp)         # gen_store: keep the address
    la   t0, dma_constants.FINISHED_BITS# gen_field: the address of dma_constants.FINISHED_BITS
    lw   a0, 0(t0)          # gen_field: load dma_constants.FINISHED_BITS
    lw   t0, 16(sp)         # gen_store: the address back into t0
    sw   a0, 0(t0)          # gen_store: store it at the address
    la   t0, dma_constants.DONE_BIT# gen_field: the address of dma_constants.DONE_BIT
    lw   a0, 0(t0)          # gen_field: load dma_constants.DONE_BIT
    and  a0, s2, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, next_87     # gen_branch_false: jump when == is false
    la   t0, dma_constants.FAILED# gen_field: the address of dma_constants.FAILED
    lw   a0, 0(t0)          # gen_field: load dma_constants.FAILED
    j    dma.wait_done_end  # gen_return: go to the end of the function
    j    endif_86           # gen_if: done so skip the other branches
next_87:
endif_86:
    la   t0, dma_constants.OK# gen_field: the address of dma_constants.OK
    lw   a0, 0(t0)          # gen_field: load dma_constants.OK
    j    dma.wait_done_end  # gen_return: go to the end of the function
dma.wait_done_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.section .data
.balign 4
dma_constants.DMA_BASE:
    .word 4039114752        # gen_globals: DMA_BASE is 4 bytes
.balign 4
dma_constants.FLAGS_REG:
    .word 48                # gen_globals: FLAGS_REG is 4 bytes
.balign 4
dma_constants.CONTROL_REG:
    .word 64                # gen_globals: CONTROL_REG is 4 bytes
.balign 4
dma_constants.SIZE_REG:
    .word 68                # gen_globals: SIZE_REG is 4 bytes
.balign 4
dma_constants.SOURCE_REG:
    .word 72                # gen_globals: SOURCE_REG is 4 bytes
.balign 4
dma_constants.SOURCE_HIGH_REG:
    .word 76                # gen_globals: SOURCE_HIGH_REG is 4 bytes
.balign 4
dma_constants.DEST_REG:
    .word 80                # gen_globals: DEST_REG is 4 bytes
.balign 4
dma_constants.DEST_HIGH_REG:
    .word 84                # gen_globals: DEST_HIGH_REG is 4 bytes
.balign 4
dma_constants.CHAIN_REG:
    .word 88                # gen_globals: CHAIN_REG is 4 bytes
.balign 4
dma_constants.CHAIN_HIGH_REG:
    .word 92                # gen_globals: CHAIN_HIGH_REG is 4 bytes
.balign 4
dma_constants.WORD_COPY:
    .word 4718607           # gen_globals: WORD_COPY is 4 bytes
.balign 4
dma_constants.BURST_COPY:
    .word 71827471          # gen_globals: BURST_COPY is 4 bytes
.balign 4
dma_constants.BURST:
    .word 16                # gen_globals: BURST is 4 bytes
.balign 4
dma_constants.DONE_BIT:
    .word 65536             # gen_globals: DONE_BIT is 4 bytes
.balign 4
dma_constants.ABORTED_BIT:
    .word 256               # gen_globals: ABORTED_BIT is 4 bytes
.balign 4
dma_constants.ERROR_BIT:
    .word 1                 # gen_globals: ERROR_BIT is 4 bytes
.balign 4
dma_constants.FINISHED_BITS:
    .word 65793             # gen_globals: FINISHED_BITS is 4 bytes
.balign 4
dma_constants.LINK_CONTROL_REG:
    .word 96                # gen_globals: LINK_CONTROL_REG is 4 bytes
.balign 4
dma_constants.LINK_SIZE_REG:
    .word 100               # gen_globals: LINK_SIZE_REG is 4 bytes
.balign 4
dma_constants.LINK_SOURCE_REG:
    .word 104               # gen_globals: LINK_SOURCE_REG is 4 bytes
.balign 4
dma_constants.LINK_SOURCE_HIGH_REG:
    .word 108               # gen_globals: LINK_SOURCE_HIGH_REG is 4 bytes
.balign 4
dma_constants.LINK_DEST_REG:
    .word 112               # gen_globals: LINK_DEST_REG is 4 bytes
.balign 4
dma_constants.LINK_DEST_HIGH_REG:
    .word 116               # gen_globals: LINK_DEST_HIGH_REG is 4 bytes
.balign 4
dma_constants.LINK_CHAIN_REG:
    .word 120               # gen_globals: LINK_CHAIN_REG is 4 bytes
.balign 4
dma_constants.LINK_CHAIN_HIGH_REG:
    .word 124               # gen_globals: LINK_CHAIN_HIGH_REG is 4 bytes
.balign 4
dma_constants.FROM_UART:
    .word 165641            # gen_globals: FROM_UART is 4 bytes
.balign 4
dma_constants.LINK_DONE_BIT:
    .word 131072            # gen_globals: LINK_DONE_BIT is 4 bytes
.balign 4
dma_constants.LINK_FINISHED_BITS:
    .word 131586            # gen_globals: LINK_FINISHED_BITS is 4 bytes
.balign 4
dma_constants.OK:
    .word 0                 # gen_globals: OK is 4 bytes
.balign 4
dma_constants.FAILED:
    .word 8                 # gen_globals: FAILED is 4 bytes

.section .text

.section .data
.balign 4
fat32_constants.OS_CARD:
    .word 0                 # gen_globals: OS_CARD is 4 bytes
.balign 4
fat32_constants.GAME_CARD:
    .word 1                 # gen_globals: GAME_CARD is 4 bytes
.balign 4
fat32_constants.PARTITION_START_AT:
    .word 454               # gen_globals: PARTITION_START_AT is 4 bytes
.balign 4
fat32_constants.SIGNATURE_AT:
    .word 510               # gen_globals: SIGNATURE_AT is 4 bytes
.balign 4
fat32_constants.SIGNATURE:
    .word 43605             # gen_globals: SIGNATURE is 4 bytes
.balign 4
fat32_constants.BYTES_PER_BLOCK_AT:
    .word 11                # gen_globals: BYTES_PER_BLOCK_AT is 4 bytes
.balign 4
fat32_constants.BLOCKS_PER_CLUSTER_AT:
    .word 13                # gen_globals: BLOCKS_PER_CLUSTER_AT is 4 bytes
.balign 4
fat32_constants.RESERVED_BLOCKS_AT:
    .word 14                # gen_globals: RESERVED_BLOCKS_AT is 4 bytes
.balign 4
fat32_constants.FAT_COUNT_AT:
    .word 16                # gen_globals: FAT_COUNT_AT is 4 bytes
.balign 4
fat32_constants.BLOCKS_PER_FAT_AT:
    .word 36                # gen_globals: BLOCKS_PER_FAT_AT is 4 bytes
.balign 4
fat32_constants.TOTAL_BLOCKS_AT:
    .word 32                # gen_globals: TOTAL_BLOCKS_AT is 4 bytes
.balign 4
fat32_constants.ROOT_CLUSTER_AT:
    .word 44                # gen_globals: ROOT_CLUSTER_AT is 4 bytes
.balign 4
fat32_constants.FIRST_CLUSTER:
    .word 2                 # gen_globals: FIRST_CLUSTER is 4 bytes
.balign 4
fat32_constants.FAT_ENTRY_BYTES:
    .word 4                 # gen_globals: FAT_ENTRY_BYTES is 4 bytes
.balign 4
fat32_constants.CLUSTER_BITS:
    .word 268435455         # gen_globals: CLUSTER_BITS is 4 bytes
.balign 4
fat32_constants.END_OF_CHAIN:
    .word 268435448         # gen_globals: END_OF_CHAIN is 4 bytes
.balign 4
fat32_constants.CHAIN_END_MARK:
    .word 268435455         # gen_globals: CHAIN_END_MARK is 4 bytes
.balign 4
fat32_constants.FREE_CLUSTER:
    .word 0                 # gen_globals: FREE_CLUSTER is 4 bytes
.balign 4
fat32_constants.ENTRY_BYTES:
    .word 32                # gen_globals: ENTRY_BYTES is 4 bytes
.balign 4
fat32_constants.NAME_BYTES:
    .word 11                # gen_globals: NAME_BYTES is 4 bytes
.balign 4
fat32_constants.ATTRIBUTES_AT:
    .word 11                # gen_globals: ATTRIBUTES_AT is 4 bytes
.balign 4
fat32_constants.CLUSTER_HIGH_AT:
    .word 20                # gen_globals: CLUSTER_HIGH_AT is 4 bytes
.balign 4
fat32_constants.CLUSTER_LOW_AT:
    .word 26                # gen_globals: CLUSTER_LOW_AT is 4 bytes
.balign 4
fat32_constants.SIZE_AT:
    .word 28                # gen_globals: SIZE_AT is 4 bytes
.balign 4
fat32_constants.END_OF_FOLDER:
    .word 0                 # gen_globals: END_OF_FOLDER is 4 bytes
.balign 4
fat32_constants.DELETED:
    .word 229               # gen_globals: DELETED is 4 bytes
.balign 4
fat32_constants.LONG_NAME:
    .word 15                # gen_globals: LONG_NAME is 4 bytes
.balign 4
fat32_constants.FOLDER_BIT:
    .word 16                # gen_globals: FOLDER_BIT is 4 bytes
.balign 4
fat32_constants.FILE_ATTRIBUTES:
    .word 32                # gen_globals: FILE_ATTRIBUTES is 4 bytes
.balign 4
fat32_constants.NAME_PART_BYTES:
    .word 8                 # gen_globals: NAME_PART_BYTES is 4 bytes
.balign 4
fat32_constants.ENDING_BYTES:
    .word 3                 # gen_globals: ENDING_BYTES is 4 bytes
.balign 4
fat32_constants.SLASH_CHAR:
    .word 47                # gen_globals: SLASH_CHAR is 4 bytes
.balign 4
fat32_constants.DOT_CHAR:
    .word 46                # gen_globals: DOT_CHAR is 4 bytes
.balign 4
fat32_constants.SPACE_CHAR:
    .word 32                # gen_globals: SPACE_CHAR is 4 bytes
.balign 4
fat32_constants.UNDERSCORE_CHAR:
    .word 95                # gen_globals: UNDERSCORE_CHAR is 4 bytes
.balign 4
fat32_constants.DASH_CHAR:
    .word 45                # gen_globals: DASH_CHAR is 4 bytes
.balign 4
fat32_constants.LOWER_A_CHAR:
    .word 97                # gen_globals: LOWER_A_CHAR is 4 bytes
.balign 4
fat32_constants.LOWER_Z_CHAR:
    .word 122               # gen_globals: LOWER_Z_CHAR is 4 bytes
.balign 4
fat32_constants.UPPER_A_CHAR:
    .word 65                # gen_globals: UPPER_A_CHAR is 4 bytes
.balign 4
fat32_constants.UPPER_Z_CHAR:
    .word 90                # gen_globals: UPPER_Z_CHAR is 4 bytes
.balign 4
fat32_constants.DIGIT_0_CHAR:
    .word 48                # gen_globals: DIGIT_0_CHAR is 4 bytes
.balign 4
fat32_constants.DIGIT_9_CHAR:
    .word 57                # gen_globals: DIGIT_9_CHAR is 4 bytes
.balign 4
fat32_constants.LOWER_TO_UPPER:
    .word 32                # gen_globals: LOWER_TO_UPPER is 4 bytes
.balign 4
fat32_constants.NOT_ALLOWED:
    .word 4294967295        # gen_globals: NOT_ALLOWED is 4 bytes
.balign 4
fat32_constants.NOT_FAT32:
    .word 10                # gen_globals: NOT_FAT32 is 4 bytes
.balign 4
fat32_constants.NOT_FOUND:
    .word 11                # gen_globals: NOT_FOUND is 4 bytes
.balign 4
fat32_constants.BAD_NAME:
    .word 12                # gen_globals: BAD_NAME is 4 bytes
.balign 4
fat32_constants.TOO_BIG:
    .word 13                # gen_globals: TOO_BIG is 4 bytes
.balign 4
fat32_constants.NOT_A_FOLDER:
    .word 14                # gen_globals: NOT_A_FOLDER is 4 bytes
.balign 4
fat32_constants.NO_ROOM:
    .word 15                # gen_globals: NO_ROOM is 4 bytes
.balign 4
fat32_constants.FOLDER_FULL:
    .word 16                # gen_globals: FOLDER_FULL is 4 bytes
.balign 4
fat32_constants.NOT_A_FILE:
    .word 17                # gen_globals: NOT_A_FILE is 4 bytes
.balign 4
fat32_constants.ALREADY_THERE:
    .word 18                # gen_globals: ALREADY_THERE is 4 bytes
.balign 4
fat32_constants.NOT_EMPTY:
    .word 19                # gen_globals: NOT_EMPTY is 4 bytes
.balign 4
fat32_constants.MAX_RUNS:
    .word 16                # gen_globals: MAX_RUNS is 4 bytes
.balign 4
fat32_constants.PIECE_CLUSTERS:
    .word 4                 # gen_globals: PIECE_CLUSTERS is 4 bytes

.section .text

.section .data
.balign 4
fat32.partition_start_per_card:
    .zero 8                 # gen_global_array: the rest of partition_start_per_card is 0
.balign 4
fat32.blocks_per_cluster_per_card:
    .zero 8                 # gen_global_array: the rest of blocks_per_cluster_per_card is 0
.balign 4
fat32.fat_start_per_card:
    .zero 8                 # gen_global_array: the rest of fat_start_per_card is 0
.balign 4
fat32.data_start_per_card:
    .zero 8                 # gen_global_array: the rest of data_start_per_card is 0
.balign 4
fat32.root_cluster_per_card:
    .zero 8                 # gen_global_array: the rest of root_cluster_per_card is 0
.balign 4
fat32.fat_count_per_card:
    .zero 8                 # gen_global_array: the rest of fat_count_per_card is 0
.balign 4
fat32.blocks_per_fat_per_card:
    .zero 8                 # gen_global_array: the rest of blocks_per_fat_per_card is 0
.balign 4
fat32.cluster_count_per_card:
    .zero 8                 # gen_global_array: the rest of cluster_count_per_card is 0
.balign 1
fat32.work:
    .zero 512               # gen_global_array: the rest of work is 0
.balign 1
fat32.fat_cache:
    .zero 512               # gen_global_array: the rest of fat_cache is 0
.balign 4
fat32.fat_cache_card:
    .word 4294967295        # gen_globals: fat_cache_card is 4 bytes
.balign 4
fat32.fat_cache_block:
    .word 4294967295        # gen_globals: fat_cache_block is 4 bytes
.balign 1
fat32.wanted:
    .zero 11                # gen_global_array: the rest of wanted is 0

.section .text

.globl fat32.read16
fat32.read16:
    addi sp, sp, -64        # gen_function: take the stack chunk
    sw   ra, 60(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input at
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 4(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    lw   t0, 4(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 8(sp)          # gen_declare: store it in low
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 12(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 1              # gen_value: the number 1
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 12(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 16(sp)         # gen_declare: store it in high
    lw   a0, 8(sp)          # gen_value: load low
    sw   a0, 20(sp)         # gen_binary: keep the left side of OR
    lw   a0, 16(sp)         # gen_value: load high
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 8              # gen_value: the number 8
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    lw   t0, 20(sp)         # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    j    fat32.read16_end   # gen_return: go to the end of the function
fat32.read16_end:
    lw   ra, 60(sp)         # gen_function: load the return address back
    addi sp, sp, 64         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.read32
fat32.read32:
    addi sp, sp, -64        # gen_function: take the stack chunk
    sw   ra, 60(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input at
    lw   a0, 0(sp)          # gen_value: load at
    sw   a0, 4(sp)          # gen_call: keep input 1
    lw   a0, 4(sp)          # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    sw   a0, 8(sp)          # gen_binary: keep the left side of OR
    lw   a0, 0(sp)          # gen_value: load at
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 2              # gen_value: the number 2
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 12(sp)         # gen_call: keep input 1
    lw   a0, 12(sp)         # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 16             # gen_value: the number 16
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    lw   t0, 8(sp)          # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    j    fat32.read32_end   # gen_return: go to the end of the function
fat32.read32_end:
    lw   ra, 60(sp)         # gen_function: load the return address back
    addi sp, sp, 64         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write16
fat32.write16:
    addi sp, sp, -80        # gen_function: take the stack chunk
    sw   ra, 76(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input at
    sw   a1, 4(sp)          # gen_function: store the input value
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 8(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    lw   t0, 8(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 12(sp)         # gen_assign_index: keep the address
    lw   a0, 4(sp)          # gen_value: load value
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 255            # gen_value: the number 0xFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 12(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 16(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 1              # gen_value: the number 1
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 16(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 20(sp)         # gen_assign_index: keep the address
    lw   a0, 4(sp)          # gen_value: load value
    mv   t0, a0             # gen_binary: keep the left side of SHR in t0
    li   a0, 8              # gen_value: the number 8
    sra  a0, t0, a0         # gen_binary: move the bits of left down and keep the sign
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 255            # gen_value: the number 0xFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 20(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
fat32.write16_end:
    lw   ra, 76(sp)         # gen_function: load the return address back
    addi sp, sp, 80         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write32
fat32.write32:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input at
    sw   a1, 4(sp)          # gen_function: store the input value
    lw   a0, 0(sp)          # gen_value: load at
    sw   a0, 8(sp)          # gen_call: keep input 1
    lw   a0, 4(sp)          # gen_value: load value
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 12(sp)         # gen_call: keep input 2
    lw   a0, 8(sp)          # gen_call: input 1 into a0
    lw   a1, 12(sp)         # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
    lw   a0, 0(sp)          # gen_value: load at
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 2              # gen_value: the number 2
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 16(sp)         # gen_call: keep input 1
    lw   a0, 4(sp)          # gen_value: load value
    mv   t0, a0             # gen_binary: keep the left side of SHR in t0
    li   a0, 16             # gen_value: the number 16
    sra  a0, t0, a0         # gen_binary: move the bits of left down and keep the sign
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 20(sp)         # gen_call: keep input 2
    lw   a0, 16(sp)         # gen_call: input 1 into a0
    lw   a1, 20(sp)         # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
fat32.write32_end:
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.base_of
fat32.base_of:
    addi sp, sp, -32        # gen_function: take the stack chunk
    sw   ra, 28(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 4(sp)          # gen_binary: keep the left side of ==
    la   t0, fat32_constants.OS_CARD# gen_field: the address of fat32_constants.OS_CARD
    lw   a0, 0(t0)          # gen_field: load fat32_constants.OS_CARD
    lw   t0, 4(sp)          # gen_binary: get the left side of == back
    bne t0, a0, next_89     # gen_branch_false: jump when == is false
    la   t0, card_constants.SLOT_SD_BASE# gen_field: the address of card_constants.SLOT_SD_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.SLOT_SD_BASE
    j    fat32.base_of_end  # gen_return: go to the end of the function
    j    endif_88           # gen_if: done so skip the other branches
next_89:
endif_88:
    la   t0, card_constants.BREAKOUT_SD_BASE# gen_field: the address of card_constants.BREAKOUT_SD_BASE
    lw   a0, 0(t0)          # gen_field: load card_constants.BREAKOUT_SD_BASE
    j    fat32.base_of_end  # gen_return: go to the end of the function
fat32.base_of_end:
    lw   ra, 28(sp)         # gen_function: load the return address back
    addi sp, sp, 32         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.start
fat32.start:
    addi sp, sp, -400       # gen_function: take the stack chunk
    sw   ra, 396(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    li   a0, 1              # gen_value: the number 1
    neg  a0, a0             # gen_unary: flip the sign
    la   t0, fat32.fat_cache_block# gen_assign: the address of fat_cache_block
    sw   a0, 0(t0)          # gen_assign: store it in fat_cache_block
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 4(sp)          # gen_call: keep input 1
    lw   a0, 4(sp)          # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 8(sp)          # gen_declare: store it in base
    lw   a0, 8(sp)          # gen_value: load base
    sw   a0, 12(sp)         # gen_call: keep input 1
    li   a0, 0              # gen_value: the number 0
    sw   a0, 16(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 20(sp)         # gen_call: keep input 3
    lw   a0, 12(sp)         # gen_call: input 1 into a0
    lw   a1, 16(sp)         # gen_call: input 2 into a1
    lw   a2, 20(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    sw   a0, 24(sp)         # gen_declare: store it in result
    lw   a0, 24(sp)         # gen_value: load result
    sw   a0, 28(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 28(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_91     # gen_branch_false: jump when != is false
    lw   a0, 24(sp)         # gen_value: load result
    j    fat32.start_end    # gen_return: go to the end of the function
    j    endif_90           # gen_if: done so skip the other branches
next_91:
endif_90:
    la   t0, fat32_constants.SIGNATURE_AT# gen_field: the address of fat32_constants.SIGNATURE_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIGNATURE_AT
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    sw   a0, 36(sp)         # gen_binary: keep the left side of !=
    la   t0, fat32_constants.SIGNATURE# gen_field: the address of fat32_constants.SIGNATURE
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIGNATURE
    lw   t0, 36(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_93     # gen_branch_false: jump when != is false
    la   t0, fat32_constants.NOT_FAT32# gen_field: the address of fat32_constants.NOT_FAT32
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FAT32
    j    fat32.start_end    # gen_return: go to the end of the function
    j    endif_92           # gen_if: done so skip the other branches
next_93:
endif_92:
    la   a0, fat32.partition_start_per_card# gen_address: the address of partition_start_per_card
    sw   a0, 40(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 40(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 44(sp)         # gen_assign_index: keep the address
    la   t0, fat32_constants.PARTITION_START_AT# gen_field: the address of fat32_constants.PARTITION_START_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.PARTITION_START_AT
    sw   a0, 48(sp)         # gen_call: keep input 1
    lw   a0, 48(sp)         # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    lw   t0, 44(sp)         # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 8(sp)          # gen_value: load base
    sw   a0, 52(sp)         # gen_call: keep input 1
    la   a0, fat32.partition_start_per_card# gen_address: the address of partition_start_per_card
    sw   a0, 56(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 56(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 60(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 64(sp)         # gen_call: keep input 3
    lw   a0, 52(sp)         # gen_call: input 1 into a0
    lw   a1, 60(sp)         # gen_call: input 2 into a1
    lw   a2, 64(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    sw   a0, 24(sp)         # gen_assign: store it in result
    lw   a0, 24(sp)         # gen_value: load result
    sw   a0, 68(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 68(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_95     # gen_branch_false: jump when != is false
    lw   a0, 24(sp)         # gen_value: load result
    j    fat32.start_end    # gen_return: go to the end of the function
    j    endif_94           # gen_if: done so skip the other branches
next_95:
endif_94:
    la   t0, fat32_constants.SIGNATURE_AT# gen_field: the address of fat32_constants.SIGNATURE_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIGNATURE_AT
    sw   a0, 72(sp)         # gen_call: keep input 1
    lw   a0, 72(sp)         # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    sw   a0, 76(sp)         # gen_binary: keep the left side of !=
    la   t0, fat32_constants.SIGNATURE# gen_field: the address of fat32_constants.SIGNATURE
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIGNATURE
    lw   t0, 76(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_97     # gen_branch_false: jump when != is false
    la   t0, fat32_constants.NOT_FAT32# gen_field: the address of fat32_constants.NOT_FAT32
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FAT32
    j    fat32.start_end    # gen_return: go to the end of the function
    j    endif_96           # gen_if: done so skip the other branches
next_97:
endif_96:
    la   t0, fat32_constants.BYTES_PER_BLOCK_AT# gen_field: the address of fat32_constants.BYTES_PER_BLOCK_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BYTES_PER_BLOCK_AT
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    sw   a0, 84(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    lw   t0, 84(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_99     # gen_branch_false: jump when != is false
    la   t0, fat32_constants.NOT_FAT32# gen_field: the address of fat32_constants.NOT_FAT32
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FAT32
    j    fat32.start_end    # gen_return: go to the end of the function
    j    endif_98           # gen_if: done so skip the other branches
next_99:
endif_98:
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 88(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 88(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 92(sp)         # gen_assign_index: keep the address
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 96(sp)         # gen_address: keep where item 0 is
    la   t0, fat32_constants.BLOCKS_PER_CLUSTER_AT# gen_field: the address of fat32_constants.BLOCKS_PER_CLUSTER_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BLOCKS_PER_CLUSTER_AT
    lw   t0, 96(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    lw   t0, 92(sp)         # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.root_cluster_per_card# gen_address: the address of root_cluster_per_card
    sw   a0, 100(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 100(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 104(sp)        # gen_assign_index: keep the address
    la   t0, fat32_constants.ROOT_CLUSTER_AT# gen_field: the address of fat32_constants.ROOT_CLUSTER_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ROOT_CLUSTER_AT
    sw   a0, 108(sp)        # gen_call: keep input 1
    lw   a0, 108(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    lw   t0, 104(sp)        # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.fat_start_per_card# gen_address: the address of fat_start_per_card
    sw   a0, 112(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 112(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 116(sp)        # gen_assign_index: keep the address
    la   a0, fat32.partition_start_per_card# gen_address: the address of partition_start_per_card
    sw   a0, 120(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 120(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 124(sp)        # gen_binary: keep the left side of +
    la   t0, fat32_constants.RESERVED_BLOCKS_AT# gen_field: the address of fat32_constants.RESERVED_BLOCKS_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.RESERVED_BLOCKS_AT
    sw   a0, 128(sp)        # gen_call: keep input 1
    lw   a0, 128(sp)        # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    lw   t0, 124(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 116(sp)        # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 132(sp)        # gen_address: keep where item 0 is
    la   t0, fat32_constants.FAT_COUNT_AT# gen_field: the address of fat32_constants.FAT_COUNT_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FAT_COUNT_AT
    lw   t0, 132(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 136(sp)        # gen_declare: store it in fats
    la   a0, fat32.fat_count_per_card# gen_address: the address of fat_count_per_card
    sw   a0, 140(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 140(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    mv   t0, a0             # gen_assign_index: keep the address in t0
    lw   a0, 136(sp)        # gen_value: load fats
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.blocks_per_fat_per_card# gen_address: the address of blocks_per_fat_per_card
    sw   a0, 144(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 144(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 148(sp)        # gen_assign_index: keep the address
    la   t0, fat32_constants.BLOCKS_PER_FAT_AT# gen_field: the address of fat32_constants.BLOCKS_PER_FAT_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BLOCKS_PER_FAT_AT
    sw   a0, 152(sp)        # gen_call: keep input 1
    lw   a0, 152(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    lw   t0, 148(sp)        # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   a0, fat32.data_start_per_card# gen_address: the address of data_start_per_card
    sw   a0, 156(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 156(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 160(sp)        # gen_assign_index: keep the address
    la   a0, fat32.fat_start_per_card# gen_address: the address of fat_start_per_card
    sw   a0, 164(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 164(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 168(sp)        # gen_binary: keep the left side of +
    lw   a0, 136(sp)        # gen_value: load fats
    sw   a0, 172(sp)        # gen_binary: keep the left side of *
    la   a0, fat32.blocks_per_fat_per_card# gen_address: the address of blocks_per_fat_per_card
    sw   a0, 176(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 176(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 172(sp)        # gen_binary: get the left side of * back
    mul  a0, t0, a0         # gen_binary: left * right
    lw   t0, 168(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 160(sp)        # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   t0, fat32_constants.TOTAL_BLOCKS_AT# gen_field: the address of fat32_constants.TOTAL_BLOCKS_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.TOTAL_BLOCKS_AT
    sw   a0, 180(sp)        # gen_call: keep input 1
    lw   a0, 180(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    sw   a0, 184(sp)        # gen_binary: keep the left side of -
    la   a0, fat32.data_start_per_card# gen_address: the address of data_start_per_card
    sw   a0, 188(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 188(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 192(sp)        # gen_binary: keep the left side of -
    la   a0, fat32.partition_start_per_card# gen_address: the address of partition_start_per_card
    sw   a0, 196(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 196(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 192(sp)        # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    lw   t0, 184(sp)        # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    sw   a0, 200(sp)        # gen_declare: store it in data_blocks
    la   a0, fat32.cluster_count_per_card# gen_address: the address of cluster_count_per_card
    sw   a0, 204(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 204(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 208(sp)        # gen_assign_index: keep the address
    lw   a0, 200(sp)        # gen_value: load data_blocks
    sw   a0, 212(sp)        # gen_binary: keep the left side of /
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 216(sp)        # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 216(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 212(sp)        # gen_binary: get the left side of / back
    div  a0, t0, a0         # gen_binary: left / right
    lw   t0, 208(sp)        # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.start_end    # gen_return: go to the end of the function
fat32.start_end:
    lw   ra, 396(sp)        # gen_function: load the return address back
    addi sp, sp, 400        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.blocks_per_cluster
fat32.blocks_per_cluster:
    addi sp, sp, -32        # gen_function: take the stack chunk
    sw   ra, 28(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 4(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 4(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    j    fat32.blocks_per_cluster_end# gen_return: go to the end of the function
fat32.blocks_per_cluster_end:
    lw   ra, 28(sp)         # gen_function: load the return address back
    addi sp, sp, 32         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.cluster_block
fat32.cluster_block:
    addi sp, sp, -64        # gen_function: take the stack chunk
    sw   ra, 60(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a1, 4(sp)          # gen_function: store the input cluster
    lw   a0, 4(sp)          # gen_value: load cluster
    sw   a0, 8(sp)          # gen_binary: keep the left side of -
    la   t0, fat32_constants.FIRST_CLUSTER# gen_field: the address of fat32_constants.FIRST_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FIRST_CLUSTER
    lw   t0, 8(sp)          # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    sw   a0, 12(sp)         # gen_declare: store it in clusters_in
    la   a0, fat32.data_start_per_card# gen_address: the address of data_start_per_card
    sw   a0, 16(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 16(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 20(sp)         # gen_binary: keep the left side of +
    lw   a0, 12(sp)         # gen_value: load clusters_in
    sw   a0, 24(sp)         # gen_binary: keep the left side of *
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 28(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 28(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 24(sp)         # gen_binary: get the left side of * back
    mul  a0, t0, a0         # gen_binary: left * right
    lw   t0, 20(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    j    fat32.cluster_block_end# gen_return: go to the end of the function
fat32.cluster_block_end:
    lw   ra, 60(sp)         # gen_function: load the return address back
    addi sp, sp, 64         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.next_cluster
fat32.next_cluster:
    addi sp, sp, -272       # gen_function: take the stack chunk
    sw   ra, 268(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a1, 4(sp)          # gen_function: store the input cluster
    sw   a2, 8(sp)          # gen_function: store the input answer
    lw   a0, 4(sp)          # gen_value: load cluster
    sw   a0, 12(sp)         # gen_binary: keep the left side of *
    la   t0, fat32_constants.FAT_ENTRY_BYTES# gen_field: the address of fat32_constants.FAT_ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FAT_ENTRY_BYTES
    lw   t0, 12(sp)         # gen_binary: get the left side of * back
    mul  a0, t0, a0         # gen_binary: left * right
    sw   a0, 16(sp)         # gen_declare: store it in at
    la   a0, fat32.fat_start_per_card# gen_address: the address of fat_start_per_card
    sw   a0, 20(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 20(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 24(sp)         # gen_binary: keep the left side of +
    lw   a0, 16(sp)         # gen_value: load at
    sw   a0, 28(sp)         # gen_binary: keep the left side of /
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    lw   t0, 28(sp)         # gen_binary: get the left side of / back
    div  a0, t0, a0         # gen_binary: left / right
    lw   t0, 24(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 32(sp)         # gen_declare: store it in fat_block
    lw   a0, 16(sp)         # gen_value: load at
    sw   a0, 36(sp)         # gen_binary: keep the left side of %
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    lw   t0, 36(sp)         # gen_binary: get the left side of % back
    rem  a0, t0, a0         # gen_binary: what is left over after left / right
    sw   a0, 40(sp)         # gen_declare: store it in in_block
    la   a0, fat32.fat_cache_card# gen_value: the address of fat_cache_card
    lw   a0, 0(a0)          # gen_value: load fat_cache_card
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    lw   a0, 0(sp)          # gen_value: load which
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
    bnez a0, skip_102       # gen_binary: left is true so the right side of or is skipped
    la   a0, fat32.fat_cache_block# gen_value: the address of fat_cache_block
    lw   a0, 0(a0)          # gen_value: load fat_cache_block
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    lw   a0, 32(sp)         # gen_value: load fat_block
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
skip_102:
    beqz a0, next_101       # gen_branch_false: false so jump
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 44(sp)         # gen_call: keep input 1
    lw   a0, 44(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 48(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_value: load fat_block
    sw   a0, 52(sp)         # gen_call: keep input 2
    la   t0, fat32.fat_cache# gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 56(sp)         # gen_call: keep input 3
    lw   a0, 48(sp)         # gen_call: input 1 into a0
    lw   a1, 52(sp)         # gen_call: input 2 into a1
    lw   a2, 56(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    sw   a0, 60(sp)         # gen_declare: store it in result
    lw   a0, 60(sp)         # gen_value: load result
    sw   a0, 64(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 64(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_104    # gen_branch_false: jump when != is false
    li   a0, 1              # gen_value: the number 1
    neg  a0, a0             # gen_unary: flip the sign
    la   t0, fat32.fat_cache_block# gen_assign: the address of fat_cache_block
    sw   a0, 0(t0)          # gen_assign: store it in fat_cache_block
    lw   a0, 60(sp)         # gen_value: load result
    j    fat32.next_cluster_end# gen_return: go to the end of the function
    j    endif_103          # gen_if: done so skip the other branches
next_104:
endif_103:
    lw   a0, 0(sp)          # gen_value: load which
    la   t0, fat32.fat_cache_card# gen_assign: the address of fat_cache_card
    sw   a0, 0(t0)          # gen_assign: store it in fat_cache_card
    lw   a0, 32(sp)         # gen_value: load fat_block
    la   t0, fat32.fat_cache_block# gen_assign: the address of fat_cache_block
    sw   a0, 0(t0)          # gen_assign: store it in fat_cache_block
    j    endif_100          # gen_if: done so skip the other branches
next_101:
endif_100:
    la   a0, fat32.fat_cache# gen_address: the address of fat_cache
    sw   a0, 68(sp)         # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load in_block
    lw   t0, 68(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 72(sp)         # gen_binary: keep the left side of OR
    la   a0, fat32.fat_cache# gen_address: the address of fat_cache
    sw   a0, 76(sp)         # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load in_block
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 1              # gen_value: the number 1
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 76(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 8              # gen_value: the number 8
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    lw   t0, 72(sp)         # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    sw   a0, 80(sp)         # gen_binary: keep the left side of OR
    la   a0, fat32.fat_cache# gen_address: the address of fat_cache
    sw   a0, 84(sp)         # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load in_block
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 2              # gen_value: the number 2
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 84(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 16             # gen_value: the number 16
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    lw   t0, 80(sp)         # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    sw   a0, 88(sp)         # gen_binary: keep the left side of OR
    la   a0, fat32.fat_cache# gen_address: the address of fat_cache
    sw   a0, 92(sp)         # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load in_block
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 3              # gen_value: the number 3
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 92(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of SHL in t0
    li   a0, 24             # gen_value: the number 24
    sll  a0, t0, a0         # gen_binary: move the bits of left up by right places
    lw   t0, 88(sp)         # gen_binary: get the left side of OR back
    or   a0, t0, a0         # gen_binary: keep the bits that are 1 in either
    sw   a0, 96(sp)         # gen_declare: store it in entry
    lw   a0, 8(sp)          # gen_value: load answer
    sw   a0, 100(sp)        # gen_assign_follow: keep the address
    lw   a0, 96(sp)         # gen_value: load entry
    sw   a0, 104(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.CLUSTER_BITS# gen_field: the address of fat32_constants.CLUSTER_BITS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_BITS
    lw   t0, 104(sp)        # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    lw   t0, 100(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.next_cluster_end# gen_return: go to the end of the function
fat32.next_cluster_end:
    lw   ra, 268(sp)        # gen_function: load the return address back
    addi sp, sp, 272        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.root_folder
fat32.root_folder:
    addi sp, sp, -32        # gen_function: take the stack chunk
    sw   ra, 28(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    la   a0, fat32.root_cluster_per_card# gen_address: the address of root_cluster_per_card
    sw   a0, 4(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 4(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    j    fat32.root_folder_end# gen_return: go to the end of the function
fat32.root_folder_end:
    lw   ra, 28(sp)         # gen_function: load the return address back
    addi sp, sp, 32         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.name_matches
fat32.name_matches:
    addi sp, sp, -80        # gen_function: take the stack chunk
    sw   ra, 76(sp)         # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    mv   s1, a0             # gen_function: the input at lives in this register
    sw   a1, 16(sp)         # gen_function: store the input name
    li   a0, 0              # gen_value: the number 0
    mv   s2, a0             # gen_declare: i lives in this register
for_105:
    la   t0, fat32_constants.NAME_BYTES# gen_field: the address of fat32_constants.NAME_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_BYTES
    bge s2, a0, endfor_106  # gen_branch_false: jump when < is false
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 24(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s2         # gen_binary: left + right
    lw   t0, 24(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 28(sp)         # gen_binary: keep the left side of !=
    lw   a0, 16(sp)         # gen_value: load name
    sw   a0, 32(sp)         # gen_address: keep where item 0 is
    mv   a0, s2             # gen_value: i from its register
    lw   t0, 32(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    lw   t0, 28(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_109    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.name_matches_end# gen_return: go to the end of the function
    j    endif_108          # gen_if: done so skip the other branches
next_109:
endif_108:
step_107:
    addi s2, s2, 1          # gen_register_addi: add straight from the register
    j    for_105            # gen_for: go check again
endfor_106:
    li   a0, 1              # gen_value: true
    j    fat32.name_matches_end# gen_return: go to the end of the function
fat32.name_matches_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   ra, 76(sp)         # gen_function: load the return address back
    addi sp, sp, 80         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.find
fat32.find:
    addi sp, sp, -464       # gen_function: take the stack chunk
    sw   ra, 460(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input folder lives in this register
    sw   a2, 52(sp)         # gen_function: store the input name
    sw   a3, 56(sp)         # gen_function: store the input found
    mv   a0, s2             # gen_value: folder from its register
    sw   a0, 60(sp)         # gen_declare: store it in cluster
while_110:
    lw   a0, 60(sp)         # gen_value: load cluster
    sw   a0, 64(sp)         # gen_binary: keep the left side of <
    la   t0, fat32_constants.END_OF_CHAIN# gen_field: the address of fat32_constants.END_OF_CHAIN
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_CHAIN
    lw   t0, 64(sp)         # gen_binary: get the left side of < back
    bge t0, a0, endwhile_111# gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 68(sp)         # gen_call: keep input 1
    lw   a0, 60(sp)         # gen_value: load cluster
    sw   a0, 72(sp)         # gen_call: keep input 2
    lw   a0, 68(sp)         # gen_call: input 1 into a0
    lw   a1, 72(sp)         # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: b lives in this register
for_112:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s4, a0, endfor_113  # gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 84(sp)         # gen_call: keep input 1
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 88(sp)         # gen_call: keep input 1
    add  a0, s3, s4         # gen_binary: left + right
    sw   a0, 92(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 96(sp)         # gen_call: keep input 3
    lw   a0, 88(sp)         # gen_call: input 1 into a0
    lw   a1, 92(sp)         # gen_call: input 2 into a1
    lw   a2, 96(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_116    # gen_branch_false: jump when != is false
    mv   a0, s5             # gen_value: result from its register
    j    fat32.find_end     # gen_return: go to the end of the function
    j    endif_115          # gen_if: done so skip the other branches
next_116:
endif_115:
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: at lives in this register
for_117:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s6, a0, endfor_118  # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s6         # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s7, a0             # gen_declare: mark lives in this register
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 112(sp)        # gen_address: keep where item 0 is
    la   t0, fat32_constants.ATTRIBUTES_AT# gen_field: the address of fat32_constants.ATTRIBUTES_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ATTRIBUTES_AT
    add  a0, s6, a0         # gen_binary: left + right
    lw   t0, 112(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s8, a0             # gen_declare: attributes lives in this register
    la   t0, fat32_constants.END_OF_FOLDER# gen_field: the address of fat32_constants.END_OF_FOLDER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_FOLDER
    bne s7, a0, next_121    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    j    fat32.find_end     # gen_return: go to the end of the function
    j    endif_120          # gen_if: done so skip the other branches
next_121:
endif_120:
    la   t0, fat32_constants.DELETED# gen_field: the address of fat32_constants.DELETED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DELETED
    sub  a0, s7, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
    beqz a0, skip_122       # gen_binary: left is false so the right side of and is skipped
    la   t0, fat32_constants.LONG_NAME# gen_field: the address of fat32_constants.LONG_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LONG_NAME
    sub  a0, s8, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
skip_122:
    sb   a0, 120(sp)        # gen_declare: store it in real
    lb   a0, 120(sp)        # gen_value: load real
    beqz a0, skip_125       # gen_binary: left is false so the right side of and is skipped
    mv   a0, s6             # gen_value: at from its register
    sw   a0, 124(sp)        # gen_call: keep input 1
    lw   a0, 52(sp)         # gen_value: load name
    sw   a0, 128(sp)        # gen_call: keep input 2
    lw   a0, 124(sp)        # gen_call: input 1 into a0
    lw   a1, 128(sp)        # gen_call: input 2 into a1
    call fat32.name_matches # gen_call: the answer comes back in a0
skip_125:
    beqz a0, next_124       # gen_branch_false: false so jump
    la   t0, fat32_constants.CLUSTER_HIGH_AT# gen_field: the address of fat32_constants.CLUSTER_HIGH_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_HIGH_AT
    add  a0, s6, a0         # gen_binary: left + right
    sw   a0, 132(sp)        # gen_call: keep input 1
    lw   a0, 132(sp)        # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    mv   s9, a0             # gen_declare: high lives in this register
    la   t0, fat32_constants.CLUSTER_LOW_AT# gen_field: the address of fat32_constants.CLUSTER_LOW_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_LOW_AT
    add  a0, s6, a0         # gen_binary: left + right
    sw   a0, 140(sp)        # gen_call: keep input 1
    lw   a0, 140(sp)        # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    mv   s10, a0            # gen_declare: low lives in this register
    lw   a0, 56(sp)         # gen_value: load found
    addi a0, a0, 0          # gen_address: the field first is 0 bytes in
    sw   a0, 148(sp)        # gen_assign_field: keep the address
    li   a0, 16             # gen_value: the number 16
    sll  a0, s9, a0         # gen_binary: move the bits of left up by right places
    or   a0, a0, s10        # gen_binary: keep the bits that are 1 in either
    lw   t0, 148(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field first
    lw   a0, 56(sp)         # gen_value: load found
    addi a0, a0, 4          # gen_address: the field size is 4 bytes in
    sw   a0, 152(sp)        # gen_assign_field: keep the address
    la   t0, fat32_constants.SIZE_AT# gen_field: the address of fat32_constants.SIZE_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIZE_AT
    add  a0, s6, a0         # gen_binary: left + right
    sw   a0, 156(sp)        # gen_call: keep input 1
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    lw   t0, 152(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field size
    lw   a0, 56(sp)         # gen_value: load found
    addi a0, a0, 8          # gen_address: the field attributes is 8 bytes in
    sw   a0, 160(sp)        # gen_assign_field: keep the address
    mv   a0, s8             # gen_value: attributes from its register
    lw   t0, 160(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field attributes
    lw   a0, 56(sp)         # gen_value: load found
    addi a0, a0, 12         # gen_address: the field block is 12 bytes in
    sw   a0, 164(sp)        # gen_assign_field: keep the address
    add  a0, s3, s4         # gen_binary: left + right
    lw   t0, 164(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field block
    lw   a0, 56(sp)         # gen_value: load found
    addi a0, a0, 16         # gen_address: the field at is 16 bytes in
    sw   a0, 168(sp)        # gen_assign_field: keep the address
    mv   a0, s6             # gen_value: at from its register
    lw   t0, 168(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field at
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.find_end     # gen_return: go to the end of the function
    j    endif_123          # gen_if: done so skip the other branches
next_124:
endif_123:
step_119:
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    add  s6, s6, a0         # gen_binary: left + right
    j    for_117            # gen_for: go check again
endfor_118:
step_114:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_112            # gen_for: go check again
endfor_113:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 172(sp)        # gen_call: keep input 1
    lw   a0, 60(sp)         # gen_value: load cluster
    sw   a0, 176(sp)        # gen_call: keep input 2
    addi a0, sp, 60         # gen_unary: the address of cluster
    sw   a0, 180(sp)        # gen_call: keep input 3
    lw   a0, 172(sp)        # gen_call: input 1 into a0
    lw   a1, 176(sp)        # gen_call: input 2 into a1
    lw   a2, 180(sp)        # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: chain_result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_127    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: chain_result from its register
    j    fat32.find_end     # gen_return: go to the end of the function
    j    endif_126          # gen_if: done so skip the other branches
next_127:
endif_126:
    j    while_110          # gen_while: go check again
endwhile_111:
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    j    fat32.find_end     # gen_return: go to the end of the function
fat32.find_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 460(sp)        # gen_function: load the return address back
    addi sp, sp, 464        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.is_real_folder
fat32.is_real_folder:
    addi sp, sp, -96        # gen_function: take the stack chunk
    sw   ra, 92(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input at
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 4(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    lw   t0, 4(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 8(sp)          # gen_declare: store it in mark
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 12(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load at
    sw   a0, 16(sp)         # gen_binary: keep the left side of +
    la   t0, fat32_constants.ATTRIBUTES_AT# gen_field: the address of fat32_constants.ATTRIBUTES_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ATTRIBUTES_AT
    lw   t0, 16(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 12(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 20(sp)         # gen_declare: store it in attributes
    lw   a0, 8(sp)          # gen_value: load mark
    sw   a0, 24(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.DELETED# gen_field: the address of fat32_constants.DELETED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DELETED
    lw   t0, 24(sp)         # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    bnez a0, skip_130       # gen_binary: left is true so the right side of or is skipped
    lw   a0, 8(sp)          # gen_value: load mark
    sw   a0, 28(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.DOT_CHAR# gen_field: the address of fat32_constants.DOT_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DOT_CHAR
    lw   t0, 28(sp)         # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_130:
    beqz a0, next_129       # gen_branch_false: false so jump
    li   a0, 0              # gen_value: false
    j    fat32.is_real_folder_end# gen_return: go to the end of the function
    j    endif_128          # gen_if: done so skip the other branches
next_129:
endif_128:
    lw   a0, 20(sp)         # gen_value: load attributes
    sw   a0, 32(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.LONG_NAME# gen_field: the address of fat32_constants.LONG_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LONG_NAME
    lw   t0, 32(sp)         # gen_binary: get the left side of == back
    bne t0, a0, next_132    # gen_branch_false: jump when == is false
    li   a0, 0              # gen_value: false
    j    fat32.is_real_folder_end# gen_return: go to the end of the function
    j    endif_131          # gen_if: done so skip the other branches
next_132:
endif_131:
    lw   a0, 20(sp)         # gen_value: load attributes
    sw   a0, 36(sp)         # gen_binary: keep the left side of AND
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    lw   t0, 36(sp)         # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
    j    fat32.is_real_folder_end# gen_return: go to the end of the function
fat32.is_real_folder_end:
    lw   ra, 92(sp)         # gen_function: load the return address back
    addi sp, sp, 96         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.copy_name
fat32.copy_name:
    addi sp, sp, -128       # gen_function: take the stack chunk
    sw   ra, 124(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    mv   s1, a0             # gen_function: the input at lives in this register
    sw   a1, 16(sp)         # gen_function: store the input name
    sw   a2, 20(sp)         # gen_function: store the input length
    lw   a0, 20(sp)         # gen_value: load length
    sw   a0, 24(sp)         # gen_assign_follow: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 24(sp)         # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    li   a0, 0              # gen_value: the number 0
    mv   s2, a0             # gen_declare: i lives in this register
for_133:
    la   t0, fat32_constants.NAME_PART_BYTES# gen_field: the address of fat32_constants.NAME_PART_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_PART_BYTES
    bge s2, a0, endfor_134  # gen_branch_false: jump when < is false
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 32(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s2         # gen_binary: left + right
    lw   t0, 32(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 36(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.SPACE_CHAR# gen_field: the address of fat32_constants.SPACE_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SPACE_CHAR
    lw   t0, 36(sp)         # gen_binary: get the left side of == back
    bne t0, a0, next_137    # gen_branch_false: jump when == is false
    j    fat32.copy_name_end# gen_return: go to the end of the function
    j    endif_136          # gen_if: done so skip the other branches
next_137:
endif_136:
    lw   a0, 16(sp)         # gen_value: load name
    sw   a0, 40(sp)         # gen_address: keep where item 0 is
    mv   a0, s2             # gen_value: i from its register
    lw   t0, 40(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 44(sp)         # gen_assign_index: keep the address
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 48(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s2         # gen_binary: left + right
    lw   t0, 48(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    slli a0, a0, 24         # gen_cast: push the bottom 8 bits to the top
    srai a0, a0, 24         # gen_cast: bring them back and fill with the sign
    lw   t0, 44(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 20(sp)         # gen_value: load length
    sw   a0, 52(sp)         # gen_assign_follow: keep the address
    addi a0, s2, 1          # gen_register_addi: add straight from the register
    lw   t0, 52(sp)         # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
step_135:
    addi s2, s2, 1          # gen_register_addi: add straight from the register
    j    for_133            # gen_for: go check again
endfor_134:
fat32.copy_name_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   ra, 124(sp)        # gen_function: load the return address back
    addi sp, sp, 128        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.nth_folder
fat32.nth_folder:
    addi sp, sp, -480       # gen_function: take the stack chunk
    sw   ra, 476(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a2, 48(sp)         # gen_function: store the low half of the input path
    sw   a3, 52(sp)         # gen_function: store the high half of the input path
    mv   s2, a4             # gen_function: the input n lives in this register
    sw   a5, 60(sp)         # gen_function: store the input first
    sw   a6, 64(sp)         # gen_function: store the input name
    sw   a7, 68(sp)         # gen_function: store the input length
    li   a0, 0              # gen_value: the number 0
    sw   a0, 72(sp)         # gen_declare: store it in cluster
    li   a0, 0              # gen_value: the number 0
    sw   a0, 76(sp)         # gen_declare: store it in size
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 48(sp)         # gen_wide_value: load the low half of path
    lw   a1, 52(sp)         # gen_wide_value: load the high half of path
    sw   a0, 84(sp)         # gen_call: keep the low half of input 2
    sw   a1, 88(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 72         # gen_unary: the address of cluster
    sw   a0, 92(sp)         # gen_call: keep input 3
    addi a0, sp, 76         # gen_unary: the address of size
    sw   a0, 96(sp)         # gen_call: keep input 4
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    lw   a2, 84(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 88(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 92(sp)         # gen_call: input 3 into a4
    lw   a5, 96(sp)         # gen_call: input 4 into a5
    call fat32.find_path    # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_139    # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    fat32.nth_folder_end# gen_return: go to the end of the function
    j    endif_138          # gen_if: done so skip the other branches
next_139:
endif_138:
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: seen lives in this register
while_140:
    lw   a0, 72(sp)         # gen_value: load cluster
    sw   a0, 108(sp)        # gen_binary: keep the left side of <
    la   t0, fat32_constants.END_OF_CHAIN# gen_field: the address of fat32_constants.END_OF_CHAIN
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_CHAIN
    lw   t0, 108(sp)        # gen_binary: get the left side of < back
    bge t0, a0, endwhile_141# gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 112(sp)        # gen_call: keep input 1
    lw   a0, 72(sp)         # gen_value: load cluster
    sw   a0, 116(sp)        # gen_call: keep input 2
    lw   a0, 112(sp)        # gen_call: input 1 into a0
    lw   a1, 116(sp)        # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s5, a0             # gen_declare: block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: b lives in this register
for_142:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s6, a0, endfor_143  # gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 128(sp)        # gen_call: keep input 1
    lw   a0, 128(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 132(sp)        # gen_call: keep input 1
    add  a0, s5, s6         # gen_binary: left + right
    sw   a0, 136(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 140(sp)        # gen_call: keep input 3
    lw   a0, 132(sp)        # gen_call: input 1 into a0
    lw   a1, 136(sp)        # gen_call: input 2 into a1
    lw   a2, 140(sp)        # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_146    # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    fat32.nth_folder_end# gen_return: go to the end of the function
    j    endif_145          # gen_if: done so skip the other branches
next_146:
endif_145:
    li   a0, 0              # gen_value: the number 0
    mv   s7, a0             # gen_declare: at lives in this register
for_147:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s7, a0, endfor_148  # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s7         # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    sw   a0, 148(sp)        # gen_binary: keep the left side of ==
    la   t0, fat32_constants.END_OF_FOLDER# gen_field: the address of fat32_constants.END_OF_FOLDER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_FOLDER
    lw   t0, 148(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_151    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    j    fat32.nth_folder_end# gen_return: go to the end of the function
    j    endif_150          # gen_if: done so skip the other branches
next_151:
endif_150:
    mv   a0, s7             # gen_value: at from its register
    sw   a0, 152(sp)        # gen_call: keep input 1
    lw   a0, 152(sp)        # gen_call: input 1 into a0
    call fat32.is_real_folder# gen_call: the answer comes back in a0
    beqz a0, next_153       # gen_branch_false: false so jump
    bne s4, s2, next_155    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.CLUSTER_HIGH_AT# gen_field: the address of fat32_constants.CLUSTER_HIGH_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_HIGH_AT
    add  a0, s7, a0         # gen_binary: left + right
    sw   a0, 156(sp)        # gen_call: keep input 1
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    mv   s8, a0             # gen_declare: high lives in this register
    la   t0, fat32_constants.CLUSTER_LOW_AT# gen_field: the address of fat32_constants.CLUSTER_LOW_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_LOW_AT
    add  a0, s7, a0         # gen_binary: left + right
    sw   a0, 164(sp)        # gen_call: keep input 1
    lw   a0, 164(sp)        # gen_call: input 1 into a0
    call fat32.read16       # gen_call: the answer comes back in a0
    mv   s9, a0             # gen_declare: low lives in this register
    lw   a0, 60(sp)         # gen_value: load first
    sw   a0, 172(sp)        # gen_assign_follow: keep the address
    li   a0, 16             # gen_value: the number 16
    sll  a0, s8, a0         # gen_binary: move the bits of left up by right places
    or   a0, a0, s9         # gen_binary: keep the bits that are 1 in either
    lw   t0, 172(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    mv   a0, s7             # gen_value: at from its register
    sw   a0, 176(sp)        # gen_call: keep input 1
    lw   a0, 64(sp)         # gen_value: load name
    sw   a0, 180(sp)        # gen_call: keep input 2
    lw   a0, 68(sp)         # gen_value: load length
    sw   a0, 184(sp)        # gen_call: keep input 3
    lw   a0, 176(sp)        # gen_call: input 1 into a0
    lw   a1, 180(sp)        # gen_call: input 2 into a1
    lw   a2, 184(sp)        # gen_call: input 3 into a2
    call fat32.copy_name    # gen_call: the answer comes back in a0
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.nth_folder_end# gen_return: go to the end of the function
    j    endif_154          # gen_if: done so skip the other branches
next_155:
endif_154:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    endif_152          # gen_if: done so skip the other branches
next_153:
endif_152:
step_149:
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    add  s7, s7, a0         # gen_binary: left + right
    j    for_147            # gen_for: go check again
endfor_148:
step_144:
    addi s6, s6, 1          # gen_register_addi: add straight from the register
    j    for_142            # gen_for: go check again
endfor_143:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 188(sp)        # gen_call: keep input 1
    lw   a0, 72(sp)         # gen_value: load cluster
    sw   a0, 192(sp)        # gen_call: keep input 2
    addi a0, sp, 72         # gen_unary: the address of cluster
    sw   a0, 196(sp)        # gen_call: keep input 3
    lw   a0, 188(sp)        # gen_call: input 1 into a0
    lw   a1, 192(sp)        # gen_call: input 2 into a1
    lw   a2, 196(sp)        # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_157    # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    fat32.nth_folder_end# gen_return: go to the end of the function
    j    endif_156          # gen_if: done so skip the other branches
next_157:
endif_156:
    j    while_140          # gen_while: go check again
endwhile_141:
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    j    fat32.nth_folder_end# gen_return: go to the end of the function
fat32.nth_folder_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 476(sp)        # gen_function: load the return address back
    addi sp, sp, 480        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.card_letter
fat32.card_letter:
    addi sp, sp, -160       # gen_function: take the stack chunk
    sw   ra, 156(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input letter
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 4(sp)          # gen_binary: keep the left side of >=
    la   t0, fat32_constants.LOWER_A_CHAR# gen_field: the address of fat32_constants.LOWER_A_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LOWER_A_CHAR
    lw   t0, 4(sp)          # gen_binary: get the left side of >= back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left >= right
    beqz a0, skip_160       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 8(sp)          # gen_binary: keep the left side of <=
    la   t0, fat32_constants.LOWER_Z_CHAR# gen_field: the address of fat32_constants.LOWER_Z_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LOWER_Z_CHAR
    lw   t0, 8(sp)          # gen_binary: get the left side of <= back
    slt  a0, a0, t0         # gen_binary: 1 if left > right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left <= right
skip_160:
    beqz a0, next_159       # gen_branch_false: false so jump
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 12(sp)         # gen_binary: keep the left side of -
    la   t0, fat32_constants.LOWER_TO_UPPER# gen_field: the address of fat32_constants.LOWER_TO_UPPER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LOWER_TO_UPPER
    lw   t0, 12(sp)         # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    j    fat32.card_letter_end# gen_return: go to the end of the function
    j    endif_158          # gen_if: done so skip the other branches
next_159:
endif_158:
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 16(sp)         # gen_binary: keep the left side of >=
    la   t0, fat32_constants.UPPER_A_CHAR# gen_field: the address of fat32_constants.UPPER_A_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.UPPER_A_CHAR
    lw   t0, 16(sp)         # gen_binary: get the left side of >= back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left >= right
    beqz a0, skip_161       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 20(sp)         # gen_binary: keep the left side of <=
    la   t0, fat32_constants.UPPER_Z_CHAR# gen_field: the address of fat32_constants.UPPER_Z_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.UPPER_Z_CHAR
    lw   t0, 20(sp)         # gen_binary: get the left side of <= back
    slt  a0, a0, t0         # gen_binary: 1 if left > right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left <= right
skip_161:
    sb   a0, 24(sp)         # gen_declare: store it in upper
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 28(sp)         # gen_binary: keep the left side of >=
    la   t0, fat32_constants.DIGIT_0_CHAR# gen_field: the address of fat32_constants.DIGIT_0_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DIGIT_0_CHAR
    lw   t0, 28(sp)         # gen_binary: get the left side of >= back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left >= right
    beqz a0, skip_162       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 32(sp)         # gen_binary: keep the left side of <=
    la   t0, fat32_constants.DIGIT_9_CHAR# gen_field: the address of fat32_constants.DIGIT_9_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DIGIT_9_CHAR
    lw   t0, 32(sp)         # gen_binary: get the left side of <= back
    slt  a0, a0, t0         # gen_binary: 1 if left > right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left <= right
skip_162:
    sb   a0, 36(sp)         # gen_declare: store it in digit
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 40(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.UNDERSCORE_CHAR# gen_field: the address of fat32_constants.UNDERSCORE_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.UNDERSCORE_CHAR
    lw   t0, 40(sp)         # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    bnez a0, skip_163       # gen_binary: left is true so the right side of or is skipped
    lw   a0, 0(sp)          # gen_value: load letter
    sw   a0, 44(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.DASH_CHAR# gen_field: the address of fat32_constants.DASH_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DASH_CHAR
    lw   t0, 44(sp)         # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_163:
    sb   a0, 48(sp)         # gen_declare: store it in mark
    lb   a0, 24(sp)         # gen_value: load upper
    bnez a0, skip_167       # gen_binary: left is true so the right side of or is skipped
    lb   a0, 36(sp)         # gen_value: load digit
skip_167:
    bnez a0, skip_166       # gen_binary: left is true so the right side of or is skipped
    lb   a0, 48(sp)         # gen_value: load mark
skip_166:
    beqz a0, next_165       # gen_branch_false: false so jump
    lw   a0, 0(sp)          # gen_value: load letter
    j    fat32.card_letter_end# gen_return: go to the end of the function
    j    endif_164          # gen_if: done so skip the other branches
next_165:
endif_164:
    la   t0, fat32_constants.NOT_ALLOWED# gen_field: the address of fat32_constants.NOT_ALLOWED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_ALLOWED
    j    fat32.card_letter_end# gen_return: go to the end of the function
fat32.card_letter_end:
    lw   ra, 156(sp)        # gen_function: load the return address back
    addi sp, sp, 160        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.copy_letters
fat32.copy_letters:
    addi sp, sp, -160       # gen_function: take the stack chunk
    sw   ra, 156(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   a0, 32(sp)         # gen_function: store the low half of the input path
    sw   a1, 36(sp)         # gen_function: store the high half of the input path
    mv   s1, a2             # gen_function: the input first_letter lives in this register
    mv   s2, a3             # gen_function: the input count lives in this register
    sw   a4, 48(sp)         # gen_function: store the input out
    mv   s3, a5             # gen_function: the input out_at lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: i lives in this register
for_168:
    bge s4, s2, endfor_169  # gen_branch_false: jump when < is false
    lw   a0, 32(sp)         # gen_wide_value: load the low half of path
    lw   a1, 36(sp)         # gen_wide_value: load the high half of path
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s4         # gen_binary: left + right
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lb   a0, 0(a0)          # gen_index: load the item
    sw   a0, 64(sp)         # gen_call: keep input 1
    lw   a0, 64(sp)         # gen_call: input 1 into a0
    call fat32.card_letter  # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_declare: letter lives in this register
    la   t0, fat32_constants.NOT_ALLOWED# gen_field: the address of fat32_constants.NOT_ALLOWED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_ALLOWED
    bne s5, a0, next_172    # gen_branch_false: jump when == is false
    li   a0, 0              # gen_value: false
    j    fat32.copy_letters_end# gen_return: go to the end of the function
    j    endif_171          # gen_if: done so skip the other branches
next_172:
endif_171:
    lw   a0, 48(sp)         # gen_value: load out
    sw   a0, 72(sp)         # gen_address: keep where item 0 is
    add  a0, s3, s4         # gen_binary: left + right
    lw   t0, 72(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 76(sp)         # gen_assign_index: keep the address
    mv   a0, s5             # gen_value: letter from its register
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 76(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_170:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_168            # gen_for: go check again
endfor_169:
    li   a0, 1              # gen_value: true
    j    fat32.copy_letters_end# gen_return: go to the end of the function
fat32.copy_letters_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   ra, 156(sp)        # gen_function: load the return address back
    addi sp, sp, 160        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.card_name
fat32.card_name:
    addi sp, sp, -336       # gen_function: take the stack chunk
    sw   ra, 332(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   a0, 40(sp)         # gen_function: store the low half of the input path
    sw   a1, 44(sp)         # gen_function: store the high half of the input path
    mv   s1, a2             # gen_function: the input start lives in this register
    mv   s2, a3             # gen_function: the input stop lives in this register
    sw   a4, 56(sp)         # gen_function: store the input out
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_declare: i lives in this register
for_173:
    la   t0, fat32_constants.NAME_BYTES# gen_field: the address of fat32_constants.NAME_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_BYTES
    bge s3, a0, endfor_174  # gen_branch_false: jump when < is false
    lw   a0, 56(sp)         # gen_value: load out
    sw   a0, 64(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: i from its register
    lw   t0, 64(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 68(sp)         # gen_assign_index: keep the address
    la   t0, fat32_constants.SPACE_CHAR# gen_field: the address of fat32_constants.SPACE_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SPACE_CHAR
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 68(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_175:
    addi s3, s3, 1          # gen_register_addi: add straight from the register
    j    for_173            # gen_for: go check again
endfor_174:
    mv   a0, s2             # gen_value: stop from its register
    mv   s3, a0             # gen_declare: dot lives in this register
    mv   a0, s1             # gen_value: start from its register
    mv   s4, a0             # gen_declare: i lives in this register
for_176:
    bge s4, s2, endfor_177  # gen_branch_false: jump when < is false
    lw   a0, 40(sp)         # gen_wide_value: load the low half of path
    lw   a1, 44(sp)         # gen_wide_value: load the high half of path
    sw   a0, 80(sp)         # gen_address: keep where item 0 is
    mv   a0, s4             # gen_value: i from its register
    lw   t0, 80(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lb   a0, 0(a0)          # gen_index: load the item
    sw   a0, 84(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.DOT_CHAR# gen_field: the address of fat32_constants.DOT_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DOT_CHAR
    lw   t0, 84(sp)         # gen_binary: get the left side of == back
    bne t0, a0, next_180    # gen_branch_false: jump when == is false
    beq s3, s2, next_182    # gen_branch_false: jump when != is false
    la   t0, fat32_constants.BAD_NAME# gen_field: the address of fat32_constants.BAD_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BAD_NAME
    j    fat32.card_name_end# gen_return: go to the end of the function
    j    endif_181          # gen_if: done so skip the other branches
next_182:
endif_181:
    mv   a0, s4             # gen_value: i from its register
    mv   s3, a0             # gen_assign: keep it in dot
    j    endif_179          # gen_if: done so skip the other branches
next_180:
endif_179:
step_178:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_176            # gen_for: go check again
endfor_177:
    sub  s4, s3, s1         # gen_binary: left - right
    li   a0, 0              # gen_value: the number 0
    mv   s5, a0             # gen_declare: ending_length lives in this register
    bge s3, s2, next_184    # gen_branch_false: jump when < is false
    sub  a0, s2, s3         # gen_binary: left - right
    mv   t0, a0             # gen_binary: keep the left side of - in t0
    li   a0, 1              # gen_value: the number 1
    sub  s5, t0, a0         # gen_binary: left - right
    j    endif_183          # gen_if: done so skip the other branches
next_184:
endif_183:
    li   a0, 1              # gen_value: the number 1
    slt  a0, s4, a0         # gen_binary: 1 if left < right
    bnez a0, skip_187       # gen_binary: left is true so the right side of or is skipped
    la   t0, fat32_constants.NAME_PART_BYTES# gen_field: the address of fat32_constants.NAME_PART_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_PART_BYTES
    slt  a0, a0, s4         # gen_binary: 1 if left > right
skip_187:
    beqz a0, next_186       # gen_branch_false: false so jump
    la   t0, fat32_constants.BAD_NAME# gen_field: the address of fat32_constants.BAD_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BAD_NAME
    j    fat32.card_name_end# gen_return: go to the end of the function
    j    endif_185          # gen_if: done so skip the other branches
next_186:
endif_185:
    la   t0, fat32_constants.ENDING_BYTES# gen_field: the address of fat32_constants.ENDING_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENDING_BYTES
    bge a0, s5, next_189    # gen_branch_false: jump when > is false
    la   t0, fat32_constants.BAD_NAME# gen_field: the address of fat32_constants.BAD_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BAD_NAME
    j    fat32.card_name_end# gen_return: go to the end of the function
    j    endif_188          # gen_if: done so skip the other branches
next_189:
endif_188:
    lw   a0, 40(sp)         # gen_wide_value: load the low half of path
    lw   a1, 44(sp)         # gen_wide_value: load the high half of path
    sw   a0, 96(sp)         # gen_call: keep the low half of input 1
    sw   a1, 100(sp)        # gen_call: keep the high half of input 1
    mv   a0, s1             # gen_value: start from its register
    sw   a0, 104(sp)        # gen_call: keep input 2
    mv   a0, s4             # gen_value: name_length from its register
    sw   a0, 108(sp)        # gen_call: keep input 3
    lw   a0, 56(sp)         # gen_value: load out
    sw   a0, 112(sp)        # gen_call: keep input 4
    li   a0, 0              # gen_value: the number 0
    sw   a0, 116(sp)        # gen_call: keep input 5
    lw   a0, 96(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 100(sp)        # gen_call: the high half of input 1 into a1
    lw   a2, 104(sp)        # gen_call: input 2 into a2
    lw   a3, 108(sp)        # gen_call: input 3 into a3
    lw   a4, 112(sp)        # gen_call: input 4 into a4
    lw   a5, 116(sp)        # gen_call: input 5 into a5
    call fat32.copy_letters # gen_call: the answer comes back in a0
    seqz a0, a0             # gen_unary: not so 0 becomes 1 and 1 becomes 0
    beqz a0, next_191       # gen_branch_false: false so jump
    la   t0, fat32_constants.BAD_NAME# gen_field: the address of fat32_constants.BAD_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BAD_NAME
    j    fat32.card_name_end# gen_return: go to the end of the function
    j    endif_190          # gen_if: done so skip the other branches
next_191:
endif_190:
    lw   a0, 40(sp)         # gen_wide_value: load the low half of path
    lw   a1, 44(sp)         # gen_wide_value: load the high half of path
    sw   a0, 120(sp)        # gen_call: keep the low half of input 1
    sw   a1, 124(sp)        # gen_call: keep the high half of input 1
    addi a0, s3, 1          # gen_register_addi: add straight from the register
    sw   a0, 128(sp)        # gen_call: keep input 2
    mv   a0, s5             # gen_value: ending_length from its register
    sw   a0, 132(sp)        # gen_call: keep input 3
    lw   a0, 56(sp)         # gen_value: load out
    sw   a0, 136(sp)        # gen_call: keep input 4
    la   t0, fat32_constants.NAME_PART_BYTES# gen_field: the address of fat32_constants.NAME_PART_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_PART_BYTES
    sw   a0, 140(sp)        # gen_call: keep input 5
    lw   a0, 120(sp)        # gen_call: the low half of input 1 into a0
    lw   a1, 124(sp)        # gen_call: the high half of input 1 into a1
    lw   a2, 128(sp)        # gen_call: input 2 into a2
    lw   a3, 132(sp)        # gen_call: input 3 into a3
    lw   a4, 136(sp)        # gen_call: input 4 into a4
    lw   a5, 140(sp)        # gen_call: input 5 into a5
    call fat32.copy_letters # gen_call: the answer comes back in a0
    seqz a0, a0             # gen_unary: not so 0 becomes 1 and 1 becomes 0
    beqz a0, next_193       # gen_branch_false: false so jump
    la   t0, fat32_constants.BAD_NAME# gen_field: the address of fat32_constants.BAD_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.BAD_NAME
    j    fat32.card_name_end# gen_return: go to the end of the function
    j    endif_192          # gen_if: done so skip the other branches
next_193:
endif_192:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.card_name_end# gen_return: go to the end of the function
fat32.card_name_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   ra, 332(sp)        # gen_function: load the return address back
    addi sp, sp, 336        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.parent_folder
fat32.parent_folder:
    addi sp, sp, -336       # gen_function: take the stack chunk
    sw   ra, 332(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a2, 24(sp)         # gen_function: store the low half of the input path
    sw   a3, 28(sp)         # gen_function: store the high half of the input path
    sw   a4, 32(sp)         # gen_function: store the input folder
    sw   a5, 36(sp)         # gen_function: store the input name_start
    lw   a0, 32(sp)         # gen_value: load folder
    sw   a0, 40(sp)         # gen_assign_follow: keep the address
    la   t0, fat32.root_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 40(sp)         # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    li   a0, 0              # gen_value: the number 0
    mv   s2, a0             # gen_declare: start lives in this register
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    mv   t0, a0             # gen_binary: keep the left side of > in t0
    li   a0, 0              # gen_value: the number 0
    slt  a0, a0, t0         # gen_binary: 1 if left > right
    beqz a0, skip_196       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    sw   a0, 48(sp)         # gen_address: keep where item 0 is
    li   a0, 0              # gen_value: the number 0
    lw   t0, 48(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lb   a0, 0(a0)          # gen_index: load the item
    sw   a0, 52(sp)         # gen_binary: keep the left side of ==
    la   t0, fat32_constants.SLASH_CHAR# gen_field: the address of fat32_constants.SLASH_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SLASH_CHAR
    lw   t0, 52(sp)         # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_196:
    beqz a0, next_195       # gen_branch_false: false so jump
    li   a0, 1              # gen_value: the number 1
    mv   s2, a0             # gen_assign: keep it in start
    j    endif_194          # gen_if: done so skip the other branches
next_195:
endif_194:
while_197:
    li   a0, 1              # gen_value: true
    beqz a0, endwhile_198   # gen_branch_false: false so jump
    mv   a0, s2             # gen_value: start from its register
    mv   s3, a0             # gen_declare: stop lives in this register
while_199:
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    slt  a0, s3, a0         # gen_binary: 1 if left < right
    beqz a0, skip_201       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: stop from its register
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lb   a0, 0(a0)          # gen_index: load the item
    sw   a0, 64(sp)         # gen_binary: keep the left side of !=
    la   t0, fat32_constants.SLASH_CHAR# gen_field: the address of fat32_constants.SLASH_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SLASH_CHAR
    lw   t0, 64(sp)         # gen_binary: get the left side of != back
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
skip_201:
    beqz a0, endwhile_200   # gen_branch_false: false so jump
    addi s3, s3, 1          # gen_register_addi: add straight from the register
    j    while_199          # gen_while: go check again
endwhile_200:
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    blt s3, a0, next_203    # gen_branch_false: jump when >= is false
    lw   a0, 36(sp)         # gen_value: load name_start
    sw   a0, 68(sp)         # gen_assign_follow: keep the address
    mv   a0, s2             # gen_value: start from its register
    lw   t0, 68(sp)         # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.parent_folder_end# gen_return: go to the end of the function
    j    endif_202          # gen_if: done so skip the other branches
next_203:
endif_202:
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    sw   a0, 72(sp)         # gen_call: keep the low half of input 1
    sw   a1, 76(sp)         # gen_call: keep the high half of input 1
    mv   a0, s2             # gen_value: start from its register
    sw   a0, 80(sp)         # gen_call: keep input 2
    mv   a0, s3             # gen_value: stop from its register
    sw   a0, 84(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 88(sp)         # gen_call: keep input 4
    lw   a0, 72(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 76(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 80(sp)         # gen_call: input 2 into a2
    lw   a3, 84(sp)         # gen_call: input 3 into a3
    lw   a4, 88(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_205    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: result from its register
    j    fat32.parent_folder_end# gen_return: go to the end of the function
    j    endif_204          # gen_if: done so skip the other branches
next_205:
endif_204:
    addi t0, sp, 96         # gen_zero_bytes: where found starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_206:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_206   # gen_zero_bytes: again until the end
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 116(sp)        # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_value: load folder
    lw   a0, 0(a0)          # gen_follow: load what the address points to
    sw   a0, 120(sp)        # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 124(sp)        # gen_call: keep input 3
    addi a0, sp, 96         # gen_unary: the address of found
    sw   a0, 128(sp)        # gen_call: keep input 4
    lw   a0, 116(sp)        # gen_call: input 1 into a0
    lw   a1, 120(sp)        # gen_call: input 2 into a1
    lw   a2, 124(sp)        # gen_call: input 3 into a2
    lw   a3, 128(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_208    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: result from its register
    j    fat32.parent_folder_end# gen_return: go to the end of the function
    j    endif_207          # gen_if: done so skip the other branches
next_208:
endif_207:
    lw   a0, 104(sp)        # gen_field: load the field attributes
    sw   a0, 132(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    lw   t0, 132(sp)        # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    bne t0, a0, next_210    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.NOT_A_FOLDER# gen_field: the address of fat32_constants.NOT_A_FOLDER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_A_FOLDER
    j    fat32.parent_folder_end# gen_return: go to the end of the function
    j    endif_209          # gen_if: done so skip the other branches
next_210:
endif_209:
    lw   a0, 32(sp)         # gen_value: load folder
    sw   a0, 136(sp)        # gen_assign_follow: keep the address
    lw   a0, 96(sp)         # gen_field: load the field first
    lw   t0, 136(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    addi s2, s3, 1          # gen_register_addi: add straight from the register
    j    while_197          # gen_while: go check again
endwhile_198:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.parent_folder_end# gen_return: go to the end of the function
fat32.parent_folder_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   ra, 332(sp)        # gen_function: load the return address back
    addi sp, sp, 336        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.find_path
fat32.find_path:
    addi sp, sp, -240       # gen_function: take the stack chunk
    sw   ra, 236(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a2, 8(sp)          # gen_function: store the low half of the input path
    sw   a3, 12(sp)         # gen_function: store the high half of the input path
    sw   a4, 16(sp)         # gen_function: store the input first
    sw   a5, 20(sp)         # gen_function: store the input size
    li   a0, 0              # gen_value: the number 0
    sw   a0, 24(sp)         # gen_declare: store it in folder
    li   a0, 0              # gen_value: the number 0
    sw   a0, 28(sp)         # gen_declare: store it in name_start
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 36(sp)         # gen_call: keep the low half of input 2
    sw   a1, 40(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 24         # gen_unary: the address of folder
    sw   a0, 44(sp)         # gen_call: keep input 3
    addi a0, sp, 28         # gen_unary: the address of name_start
    sw   a0, 48(sp)         # gen_call: keep input 4
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    lw   a2, 36(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 40(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 44(sp)         # gen_call: input 3 into a4
    lw   a5, 48(sp)         # gen_call: input 4 into a5
    call fat32.parent_folder# gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_declare: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 56(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 56(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_212    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.find_path_end# gen_return: go to the end of the function
    j    endif_211          # gen_if: done so skip the other branches
next_212:
endif_211:
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 60(sp)         # gen_call: keep the low half of input 1
    sw   a1, 64(sp)         # gen_call: keep the high half of input 1
    lw   a0, 28(sp)         # gen_value: load name_start
    sw   a0, 68(sp)         # gen_call: keep input 2
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    sw   a0, 72(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 76(sp)         # gen_call: keep input 4
    lw   a0, 60(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 64(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 68(sp)         # gen_call: input 2 into a2
    lw   a3, 72(sp)         # gen_call: input 3 into a3
    lw   a4, 76(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 80(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 80(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_214    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.find_path_end# gen_return: go to the end of the function
    j    endif_213          # gen_if: done so skip the other branches
next_214:
endif_213:
    addi t0, sp, 84         # gen_zero_bytes: where found starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_215:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_215   # gen_zero_bytes: again until the end
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 104(sp)        # gen_call: keep input 1
    lw   a0, 24(sp)         # gen_value: load folder
    sw   a0, 108(sp)        # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 112(sp)        # gen_call: keep input 3
    addi a0, sp, 84         # gen_unary: the address of found
    sw   a0, 116(sp)        # gen_call: keep input 4
    lw   a0, 104(sp)        # gen_call: input 1 into a0
    lw   a1, 108(sp)        # gen_call: input 2 into a1
    lw   a2, 112(sp)        # gen_call: input 3 into a2
    lw   a3, 116(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 120(sp)        # gen_binary: keep the left side of ==
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 120(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_217    # gen_branch_false: jump when == is false
    lw   a0, 16(sp)         # gen_value: load first
    sw   a0, 124(sp)        # gen_assign_follow: keep the address
    lw   a0, 84(sp)         # gen_field: load the field first
    lw   t0, 124(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    lw   a0, 20(sp)         # gen_value: load size
    sw   a0, 128(sp)        # gen_assign_follow: keep the address
    lw   a0, 88(sp)         # gen_field: load the field size
    lw   t0, 128(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    j    endif_216          # gen_if: done so skip the other branches
next_217:
endif_216:
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.find_path_end# gen_return: go to the end of the function
fat32.find_path_end:
    lw   ra, 236(sp)        # gen_function: load the return address back
    addi sp, sp, 240        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.clusters_left_to_map
fat32.clusters_left_to_map:
    addi sp, sp, -64        # gen_function: take the stack chunk
    sw   ra, 60(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input reader
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 4(sp)          # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load reader
    addi a0, a0, 0          # gen_address: the field which is 0 bytes in
    lw   a0, 0(a0)          # gen_field: load the field which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 4(sp)          # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 8(sp)          # gen_binary: keep the left side of *
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    lw   t0, 8(sp)          # gen_binary: get the left side of * back
    mul  a0, t0, a0         # gen_binary: left * right
    sw   a0, 12(sp)         # gen_declare: store it in cluster_bytes
    lw   a0, 0(sp)          # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    lw   a0, 0(a0)          # gen_field: load the field size
    sw   a0, 16(sp)         # gen_binary: keep the left side of -
    lw   a0, 0(sp)          # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    lw   t0, 16(sp)         # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    lw   a0, 12(sp)         # gen_value: load cluster_bytes
    add  a0, t0, a0         # gen_binary: left + right
    mv   t0, a0             # gen_binary: keep the left side of - in t0
    li   a0, 1              # gen_value: the number 1
    sub  a0, t0, a0         # gen_binary: left - right
    mv   t0, a0             # gen_binary: keep the left side of / in t0
    lw   a0, 12(sp)         # gen_value: load cluster_bytes
    div  a0, t0, a0         # gen_binary: left / right
    j    fat32.clusters_left_to_map_end# gen_return: go to the end of the function
fat32.clusters_left_to_map_end:
    lw   ra, 60(sp)         # gen_function: load the return address back
    addi sp, sp, 64         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.map_runs
fat32.map_runs:
    addi sp, sp, -256       # gen_function: take the stack chunk
    sw   ra, 252(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   a0, 16(sp)         # gen_function: store the input reader
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    sw   a0, 20(sp)         # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 20(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_count
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 148        # gen_address: the field run_at is 148 bytes in
    sw   a0, 24(sp)         # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 24(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_at
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    sw   a0, 28(sp)         # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 28(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_done
    lw   a0, 16(sp)         # gen_value: load reader
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    call fat32.clusters_left_to_map# gen_call: the answer comes back in a0
    mv   s1, a0             # gen_declare: left lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    mv   s2, a0             # gen_declare: result lives in this register
while_218:
    li   a0, 0              # gen_value: the number 0
    slt  a0, a0, s1         # gen_binary: 1 if left > right
    beqz a0, skip_220       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_count
    sw   a0, 44(sp)         # gen_binary: keep the left side of <
    la   t0, fat32_constants.MAX_RUNS# gen_field: the address of fat32_constants.MAX_RUNS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.MAX_RUNS
    lw   t0, 44(sp)         # gen_binary: get the left side of < back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
skip_220:
    beqz a0, endwhile_219   # gen_branch_false: false so jump
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_count
    mv   s3, a0             # gen_declare: r lives in this register
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 16         # gen_address: the field run_start is 16 bytes in
    sw   a0, 52(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 52(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 56(sp)         # gen_assign_index: keep the address
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 4          # gen_address: the field cluster is 4 bytes in
    lw   a0, 0(a0)          # gen_field: load the field cluster
    lw   t0, 56(sp)         # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 80         # gen_address: the field run_length is 80 bytes in
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    mv   t0, a0             # gen_assign_index: keep the address in t0
    li   a0, 0              # gen_value: the number 0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    sw   a0, 64(sp)         # gen_assign_field: keep the address
    addi a0, s3, 1          # gen_register_addi: add straight from the register
    lw   t0, 64(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_count
    li   a0, 1              # gen_value: true
    sb   a0, 68(sp)         # gen_declare: store it in in_a_row
while_221:
    li   a0, 0              # gen_value: the number 0
    slt  a0, a0, s1         # gen_binary: 1 if left > right
    beqz a0, skip_223       # gen_binary: left is false so the right side of and is skipped
    lb   a0, 68(sp)         # gen_value: load in_a_row
skip_223:
    beqz a0, endwhile_222   # gen_branch_false: false so jump
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 4          # gen_address: the field cluster is 4 bytes in
    lw   a0, 0(a0)          # gen_field: load the field cluster
    mv   s4, a0             # gen_declare: here lives in this register
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 80         # gen_address: the field run_length is 80 bytes in
    sw   a0, 76(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 76(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 80(sp)         # gen_assign_index: keep the address
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 80         # gen_address: the field run_length is 80 bytes in
    sw   a0, 84(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 84(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 1              # gen_value: the number 1
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 80(sp)         # gen_assign_index: the address back into t0
    sw   a0, 0(t0)          # gen_assign_index: store it in the item
    addi s1, s1, -1         # gen_register_addi: add straight from the register
    li   a0, 0              # gen_value: the number 0
    bge a0, s1, next_225    # gen_branch_false: jump when > is false
    li   a0, 0              # gen_value: the number 0
    sw   a0, 88(sp)         # gen_declare: store it in next
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 0          # gen_address: the field which is 0 bytes in
    lw   a0, 0(a0)          # gen_field: load the field which
    sw   a0, 92(sp)         # gen_call: keep input 1
    mv   a0, s4             # gen_value: here from its register
    sw   a0, 96(sp)         # gen_call: keep input 2
    addi a0, sp, 88         # gen_unary: the address of next
    sw   a0, 100(sp)        # gen_call: keep input 3
    lw   a0, 92(sp)         # gen_call: input 1 into a0
    lw   a1, 96(sp)         # gen_call: input 2 into a1
    lw   a2, 100(sp)        # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_227    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.map_runs_end # gen_return: go to the end of the function
    j    endif_226          # gen_if: done so skip the other branches
next_227:
endif_226:
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 4          # gen_address: the field cluster is 4 bytes in
    sw   a0, 104(sp)        # gen_assign_field: keep the address
    lw   a0, 88(sp)         # gen_value: load next
    lw   t0, 104(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field cluster
    lw   a0, 88(sp)         # gen_value: load next
    sw   a0, 108(sp)        # gen_binary: keep the left side of ==
    addi a0, s4, 1          # gen_register_addi: add straight from the register
    lw   t0, 108(sp)        # gen_binary: get the left side of == back
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    sb   a0, 68(sp)         # gen_assign: store it in in_a_row
    j    endif_224          # gen_if: done so skip the other branches
next_225:
endif_224:
    j    while_221          # gen_while: go check again
endwhile_222:
    j    while_218          # gen_while: go check again
endwhile_219:
    mv   a0, s2             # gen_value: result from its register
    j    fat32.map_runs_end # gen_return: go to the end of the function
fat32.map_runs_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   ra, 252(sp)        # gen_function: load the return address back
    addi sp, sp, 256        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.open
fat32.open:
    addi sp, sp, -128       # gen_function: take the stack chunk
    sw   ra, 124(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a2, 8(sp)          # gen_function: store the low half of the input path
    sw   a3, 12(sp)         # gen_function: store the high half of the input path
    sw   a4, 16(sp)         # gen_function: store the input reader
    li   a0, 0              # gen_value: the number 0
    sw   a0, 20(sp)         # gen_declare: store it in first
    li   a0, 0              # gen_value: the number 0
    sw   a0, 24(sp)         # gen_declare: store it in size
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 28(sp)         # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 32(sp)         # gen_call: keep the low half of input 2
    sw   a1, 36(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 20         # gen_unary: the address of first
    sw   a0, 40(sp)         # gen_call: keep input 3
    addi a0, sp, 24         # gen_unary: the address of size
    sw   a0, 44(sp)         # gen_call: keep input 4
    lw   a0, 28(sp)         # gen_call: input 1 into a0
    lw   a2, 32(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 36(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 40(sp)         # gen_call: input 3 into a4
    lw   a5, 44(sp)         # gen_call: input 4 into a5
    call fat32.find_path    # gen_call: the answer comes back in a0
    sw   a0, 48(sp)         # gen_declare: store it in result
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 0          # gen_address: the field which is 0 bytes in
    sw   a0, 52(sp)         # gen_assign_field: keep the address
    lw   a0, 0(sp)          # gen_value: load which
    lw   t0, 52(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field which
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 4          # gen_address: the field cluster is 4 bytes in
    sw   a0, 56(sp)         # gen_assign_field: keep the address
    lw   a0, 20(sp)         # gen_value: load first
    lw   t0, 56(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field cluster
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    sw   a0, 60(sp)         # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 60(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field done
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    sw   a0, 64(sp)         # gen_assign_field: keep the address
    lw   a0, 24(sp)         # gen_value: load size
    lw   t0, 64(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field size
    lw   a0, 16(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    sw   a0, 68(sp)         # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 68(sp)         # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_count
    lw   a0, 48(sp)         # gen_value: load result
    sw   a0, 72(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 72(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_229    # gen_branch_false: jump when != is false
    lw   a0, 48(sp)         # gen_value: load result
    j    fat32.open_end     # gen_return: go to the end of the function
    j    endif_228          # gen_if: done so skip the other branches
next_229:
endif_228:
    lw   a0, 16(sp)         # gen_value: load reader
    sw   a0, 76(sp)         # gen_call: keep input 1
    lw   a0, 76(sp)         # gen_call: input 1 into a0
    call fat32.map_runs     # gen_call: the answer comes back in a0
    j    fat32.open_end     # gen_return: go to the end of the function
fat32.open_end:
    lw   ra, 124(sp)        # gen_function: load the return address back
    addi sp, sp, 128        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.finished
fat32.finished:
    addi sp, sp, -32        # gen_function: take the stack chunk
    sw   ra, 28(sp)         # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input reader
    lw   a0, 0(sp)          # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    sw   a0, 4(sp)          # gen_binary: keep the left side of >=
    lw   a0, 0(sp)          # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    lw   a0, 0(a0)          # gen_field: load the field size
    lw   t0, 4(sp)          # gen_binary: get the left side of >= back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left >= right
    j    fat32.finished_end # gen_return: go to the end of the function
fat32.finished_end:
    lw   ra, 28(sp)         # gen_function: load the return address back
    addi sp, sp, 32         # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.read_next
fat32.read_next:
    addi sp, sp, -560       # gen_function: take the stack chunk
    sw   ra, 556(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   a0, 40(sp)         # gen_function: store the input reader
    sw   a1, 44(sp)         # gen_function: store the input where
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 0          # gen_address: the field which is 0 bytes in
    lw   a0, 0(a0)          # gen_field: load the field which
    mv   s1, a0             # gen_declare: which lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    mv   s2, a0             # gen_declare: result lives in this register
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 148        # gen_address: the field run_at is 148 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_at
    sw   a0, 56(sp)         # gen_binary: keep the left side of >=
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 144        # gen_address: the field run_count is 144 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_count
    lw   t0, 56(sp)         # gen_binary: get the left side of >= back
    blt t0, a0, next_231    # gen_branch_false: jump when >= is false
    lw   a0, 40(sp)         # gen_value: load reader
    sw   a0, 60(sp)         # gen_call: keep input 1
    lw   a0, 60(sp)         # gen_call: input 1 into a0
    call fat32.map_runs     # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_233    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.read_next_end# gen_return: go to the end of the function
    j    endif_232          # gen_if: done so skip the other branches
next_233:
endif_232:
    j    endif_230          # gen_if: done so skip the other branches
next_231:
endif_230:
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 148        # gen_address: the field run_at is 148 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_at
    mv   s3, a0             # gen_declare: r lives in this register
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 80         # gen_address: the field run_length is 80 bytes in
    sw   a0, 68(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 68(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 72(sp)         # gen_binary: keep the left side of -
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_done
    lw   t0, 72(sp)         # gen_binary: get the left side of - back
    sub  s4, t0, a0         # gen_binary: left - right
    la   t0, fat32_constants.PIECE_CLUSTERS# gen_field: the address of fat32_constants.PIECE_CLUSTERS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.PIECE_CLUSTERS
    bge a0, s4, next_235    # gen_branch_false: jump when > is false
    la   t0, fat32_constants.PIECE_CLUSTERS# gen_field: the address of fat32_constants.PIECE_CLUSTERS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.PIECE_CLUSTERS
    mv   s4, a0             # gen_assign: keep it in take
    j    endif_234          # gen_if: done so skip the other branches
next_235:
endif_234:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 16         # gen_address: the field run_start is 16 bytes in
    sw   a0, 84(sp)         # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 84(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 88(sp)         # gen_binary: keep the left side of +
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_done
    lw   t0, 88(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 92(sp)         # gen_call: keep input 2
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    lw   a1, 92(sp)         # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s5, a0             # gen_declare: block lives in this register
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    mul  s6, s4, a0         # gen_binary: left * right
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    lw   a0, 0(a0)          # gen_field: load the field size
    sw   a0, 104(sp)        # gen_binary: keep the left side of -
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    lw   t0, 104(sp)        # gen_binary: get the left side of - back
    sub  a0, t0, a0         # gen_binary: left - right
    sw   a0, 108(sp)        # gen_binary: keep the left side of /
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    lw   t0, 108(sp)        # gen_binary: get the left side of / back
    div  s7, t0, a0         # gen_binary: left / right
    bge s6, s7, next_237    # gen_branch_false: jump when > is false
    mv   a0, s6             # gen_value: blocks from its register
    mv   s7, a0             # gen_assign: keep it in whole
    j    endif_236          # gen_if: done so skip the other branches
next_237:
endif_236:
    li   a0, 0              # gen_value: the number 0
    mv   s8, a0             # gen_declare: b lives in this register
    lw   a0, 44(sp)         # gen_value: load where
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 3              # gen_value: the number 3
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    beqz a0, skip_240       # gen_binary: left is false so the right side of and is skipped
    li   a0, 0              # gen_value: the number 0
    slt  a0, a0, s7         # gen_binary: 1 if left > right
skip_240:
    beqz a0, next_239       # gen_branch_false: false so jump
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 120(sp)        # gen_call: keep input 1
    lw   a0, 120(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 124(sp)        # gen_call: keep input 1
    mv   a0, s5             # gen_value: block from its register
    sw   a0, 128(sp)        # gen_call: keep input 2
    mv   a0, s7             # gen_value: whole from its register
    sw   a0, 132(sp)        # gen_call: keep input 3
    lw   a0, 44(sp)         # gen_value: load where
    sw   a0, 136(sp)        # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    lw   t0, 136(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 140(sp)        # gen_call: keep input 4
    lw   a0, 124(sp)        # gen_call: input 1 into a0
    lw   a1, 128(sp)        # gen_call: input 2 into a1
    lw   a2, 132(sp)        # gen_call: input 3 into a2
    lw   a3, 140(sp)        # gen_call: input 4 into a3
    call card.read_many     # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_242    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.read_next_end# gen_return: go to the end of the function
    j    endif_241          # gen_if: done so skip the other branches
next_242:
endif_241:
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    sw   a0, 144(sp)        # gen_assign_field: keep the address
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    sw   a0, 148(sp)        # gen_binary: keep the left side of +
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    mul  a0, s7, a0         # gen_binary: left * right
    lw   t0, 148(sp)        # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    lw   t0, 144(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field done
    mv   a0, s7             # gen_value: whole from its register
    mv   s8, a0             # gen_assign: keep it in b
    j    endif_238          # gen_if: done so skip the other branches
next_239:
endif_238:
while_243:
    slt  a0, s8, s6         # gen_binary: 1 if left < right
    beqz a0, skip_245       # gen_binary: left is false so the right side of and is skipped
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    sw   a0, 152(sp)        # gen_binary: keep the left side of <
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    lw   a0, 0(a0)          # gen_field: load the field size
    lw   t0, 152(sp)        # gen_binary: get the left side of < back
    slt  a0, t0, a0         # gen_binary: 1 if left < right
skip_245:
    beqz a0, endwhile_244   # gen_branch_false: false so jump
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 156(sp)        # gen_call: keep input 1
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 160(sp)        # gen_call: keep input 1
    add  a0, s5, s8         # gen_binary: left + right
    sw   a0, 164(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 168(sp)        # gen_call: keep input 3
    lw   a0, 160(sp)        # gen_call: input 1 into a0
    lw   a1, 164(sp)        # gen_call: input 2 into a1
    lw   a2, 168(sp)        # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_247    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.read_next_end# gen_return: go to the end of the function
    j    endif_246          # gen_if: done so skip the other branches
next_247:
endif_246:
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 12         # gen_address: the field size is 12 bytes in
    lw   a0, 0(a0)          # gen_field: load the field size
    sw   a0, 172(sp)        # gen_binary: keep the left side of -
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    lw   t0, 172(sp)        # gen_binary: get the left side of - back
    sub  s9, t0, a0         # gen_binary: left - right
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge a0, s9, next_249    # gen_branch_false: jump when > is false
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    mv   s9, a0             # gen_assign: keep it in count
    j    endif_248          # gen_if: done so skip the other branches
next_249:
endif_248:
    li   a0, 0              # gen_value: the number 0
    mv   s10, a0            # gen_declare: i lives in this register
for_250:
    bge s10, s9, endfor_251 # gen_branch_false: jump when < is false
    lw   a0, 44(sp)         # gen_value: load where
    sw   a0, 184(sp)        # gen_address: keep where item 0 is
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    add  a0, a0, s10        # gen_binary: left + right
    lw   t0, 184(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 188(sp)        # gen_assign_index: keep the address
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s10        # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    lw   t0, 188(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_252:
    addi s10, s10, 1        # gen_register_addi: add straight from the register
    j    for_250            # gen_for: go check again
endfor_251:
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    sw   a0, 192(sp)        # gen_assign_field: keep the address
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 8          # gen_address: the field done is 8 bytes in
    lw   a0, 0(a0)          # gen_field: load the field done
    add  a0, a0, s9         # gen_binary: left + right
    lw   t0, 192(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field done
    addi s8, s8, 1          # gen_register_addi: add straight from the register
    j    while_243          # gen_while: go check again
endwhile_244:
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    sw   a0, 196(sp)        # gen_assign_field: keep the address
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_done
    add  a0, a0, s4         # gen_binary: left + right
    lw   t0, 196(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_done
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    lw   a0, 0(a0)          # gen_field: load the field run_done
    sw   a0, 200(sp)        # gen_binary: keep the left side of >=
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 80         # gen_address: the field run_length is 80 bytes in
    sw   a0, 204(sp)        # gen_address: keep where item 0 is
    mv   a0, s3             # gen_value: r from its register
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 204(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 200(sp)        # gen_binary: get the left side of >= back
    blt t0, a0, next_254    # gen_branch_false: jump when >= is false
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 148        # gen_address: the field run_at is 148 bytes in
    sw   a0, 208(sp)        # gen_assign_field: keep the address
    addi a0, s3, 1          # gen_register_addi: add straight from the register
    lw   t0, 208(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_at
    lw   a0, 40(sp)         # gen_value: load reader
    addi a0, a0, 152        # gen_address: the field run_done is 152 bytes in
    sw   a0, 212(sp)        # gen_assign_field: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 212(sp)        # gen_assign_field: the address back into t0
    sw   a0, 0(t0)          # gen_assign_field: store it in the field run_done
    j    endif_253          # gen_if: done so skip the other branches
next_254:
endif_253:
    mv   a0, s2             # gen_value: result from its register
    j    fat32.read_next_end# gen_return: go to the end of the function
fat32.read_next_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   ra, 556(sp)        # gen_function: load the return address back
    addi sp, sp, 560        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.read
fat32.read:
    addi sp, sp, -336       # gen_function: take the stack chunk
    sw   ra, 332(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a2, 24(sp)         # gen_function: store the low half of the input path
    sw   a3, 28(sp)         # gen_function: store the high half of the input path
    sw   a4, 32(sp)         # gen_function: store the input where
    mv   s2, a5             # gen_function: the input room lives in this register
    sw   a6, 40(sp)         # gen_function: store the input size
    addi t0, sp, 44         # gen_zero_bytes: where reader starts
    li   t1, 156            # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_255:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_255   # gen_zero_bytes: again until the end
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 200(sp)        # gen_call: keep input 1
    lw   a0, 24(sp)         # gen_wide_value: load the low half of path
    lw   a1, 28(sp)         # gen_wide_value: load the high half of path
    sw   a0, 204(sp)        # gen_call: keep the low half of input 2
    sw   a1, 208(sp)        # gen_call: keep the high half of input 2
    addi a0, sp, 44         # gen_unary: the address of reader
    sw   a0, 212(sp)        # gen_call: keep input 3
    lw   a0, 200(sp)        # gen_call: input 1 into a0
    lw   a2, 204(sp)        # gen_call: the low half of input 2 into a2
    lw   a3, 208(sp)        # gen_call: the high half of input 2 into a3
    lw   a4, 212(sp)        # gen_call: input 3 into a4
    call fat32.open         # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_257    # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    fat32.read_end     # gen_return: go to the end of the function
    j    endif_256          # gen_if: done so skip the other branches
next_257:
endif_256:
    lw   a0, 40(sp)         # gen_value: load size
    sw   a0, 220(sp)        # gen_assign_follow: keep the address
    lw   a0, 56(sp)         # gen_field: load the field size
    lw   t0, 220(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    lw   a0, 56(sp)         # gen_field: load the field size
    bge s2, a0, next_259    # gen_branch_false: jump when > is false
    la   t0, fat32_constants.TOO_BIG# gen_field: the address of fat32_constants.TOO_BIG
    lw   a0, 0(t0)          # gen_field: load fat32_constants.TOO_BIG
    j    fat32.read_end     # gen_return: go to the end of the function
    j    endif_258          # gen_if: done so skip the other branches
next_259:
endif_258:
while_260:
    addi a0, sp, 44         # gen_unary: the address of reader
    sw   a0, 224(sp)        # gen_call: keep input 1
    lw   a0, 224(sp)        # gen_call: input 1 into a0
    call fat32.finished     # gen_call: the answer comes back in a0
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: false
    bne t0, a0, endwhile_261# gen_branch_false: jump when == is false
    addi a0, sp, 44         # gen_unary: the address of reader
    sw   a0, 228(sp)        # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_value: load where
    sw   a0, 232(sp)        # gen_call: keep input 2
    lw   a0, 228(sp)        # gen_call: input 1 into a0
    lw   a1, 232(sp)        # gen_call: input 2 into a1
    call fat32.read_next    # gen_call: the answer comes back in a0
    mv   s3, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s3, a0, next_263    # gen_branch_false: jump when != is false
    mv   a0, s3             # gen_value: result from its register
    j    fat32.read_end     # gen_return: go to the end of the function
    j    endif_262          # gen_if: done so skip the other branches
next_263:
endif_262:
    j    while_260          # gen_while: go check again
endwhile_261:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.read_end     # gen_return: go to the end of the function
fat32.read_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   ra, 332(sp)        # gen_function: load the return address back
    addi sp, sp, 336        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.set_fat_entry
fat32.set_fat_entry:
    addi sp, sp, -352       # gen_function: take the stack chunk
    sw   ra, 348(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input cluster lives in this register
    mv   s3, a2             # gen_function: the input value lives in this register
    li   a0, 1              # gen_value: the number 1
    neg  a0, a0             # gen_unary: flip the sign
    la   t0, fat32.fat_cache_block# gen_assign: the address of fat_cache_block
    sw   a0, 0(t0)          # gen_assign: store it in fat_cache_block
    la   t0, fat32_constants.FAT_ENTRY_BYTES# gen_field: the address of fat32_constants.FAT_ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FAT_ENTRY_BYTES
    mul  s4, s2, a0         # gen_binary: left * right
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    rem  s5, s4, a0         # gen_binary: what is left over after left / right
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: copy lives in this register
for_264:
    la   t0, fat32.fat_count_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s6, a0, endfor_265  # gen_branch_false: jump when < is false
    la   t0, fat32.fat_start_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 68(sp)         # gen_binary: keep the left side of +
    la   t0, fat32.blocks_per_fat_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    mul  a0, s6, a0         # gen_binary: left * right
    lw   t0, 68(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    sw   a0, 72(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    div  a0, s4, a0         # gen_binary: left / right
    lw   t0, 72(sp)         # gen_binary: get the left side of + back
    add  s7, t0, a0         # gen_binary: left + right
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 84(sp)         # gen_call: keep input 1
    mv   a0, s7             # gen_value: fat_block from its register
    sw   a0, 88(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 92(sp)         # gen_call: keep input 3
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    lw   a1, 88(sp)         # gen_call: input 2 into a1
    lw   a2, 92(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s8, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s8, a0, next_268    # gen_branch_false: jump when != is false
    mv   a0, s8             # gen_value: result from its register
    j    fat32.set_fat_entry_end# gen_return: go to the end of the function
    j    endif_267          # gen_if: done so skip the other branches
next_268:
endif_267:
    mv   a0, s5             # gen_value: in_block from its register
    sw   a0, 100(sp)        # gen_call: keep input 1
    lw   a0, 100(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    mv   s9, a0             # gen_declare: old lives in this register
    la   t0, fat32_constants.CLUSTER_BITS# gen_field: the address of fat32_constants.CLUSTER_BITS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_BITS
    and  a0, s9, a0         # gen_binary: keep the bits that are 1 in both
    sub  s10, s9, a0        # gen_binary: left - right
    mv   a0, s5             # gen_value: in_block from its register
    sw   a0, 112(sp)        # gen_call: keep input 1
    or   a0, s10, s3        # gen_binary: keep the bits that are 1 in either
    sw   a0, 116(sp)        # gen_call: keep input 2
    lw   a0, 112(sp)        # gen_call: input 1 into a0
    lw   a1, 116(sp)        # gen_call: input 2 into a1
    call fat32.write32      # gen_call: the answer comes back in a0
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 120(sp)        # gen_call: keep input 1
    lw   a0, 120(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 124(sp)        # gen_call: keep input 1
    mv   a0, s7             # gen_value: fat_block from its register
    sw   a0, 128(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 132(sp)        # gen_call: keep input 3
    lw   a0, 124(sp)        # gen_call: input 1 into a0
    lw   a1, 128(sp)        # gen_call: input 2 into a1
    lw   a2, 132(sp)        # gen_call: input 3 into a2
    call card.write_block   # gen_call: the answer comes back in a0
    mv   s8, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s8, a0, next_270    # gen_branch_false: jump when != is false
    mv   a0, s8             # gen_value: result from its register
    j    fat32.set_fat_entry_end# gen_return: go to the end of the function
    j    endif_269          # gen_if: done so skip the other branches
next_270:
endif_269:
step_266:
    addi s6, s6, 1          # gen_register_addi: add straight from the register
    j    for_264            # gen_for: go check again
endfor_265:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.set_fat_entry_end# gen_return: go to the end of the function
fat32.set_fat_entry_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 348(sp)        # gen_function: load the return address back
    addi sp, sp, 352        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.free_cluster
fat32.free_cluster:
    addi sp, sp, -272       # gen_function: take the stack chunk
    sw   ra, 268(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input from_cluster lives in this register
    sw   a2, 52(sp)         # gen_function: store the input answer
    la   t0, fat32.cluster_count_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 56(sp)         # gen_binary: keep the left side of +
    la   t0, fat32_constants.FIRST_CLUSTER# gen_field: the address of fat32_constants.FIRST_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FIRST_CLUSTER
    lw   t0, 56(sp)         # gen_binary: get the left side of + back
    add  a0, t0, a0         # gen_binary: left + right
    mv   t0, a0             # gen_binary: keep the left side of - in t0
    li   a0, 1              # gen_value: the number 1
    sub  s3, t0, a0         # gen_binary: left - right
    li   a0, 1              # gen_value: the number 1
    neg  a0, a0             # gen_unary: flip the sign
    mv   s4, a0             # gen_declare: loaded lives in this register
    mv   a0, s2             # gen_value: from_cluster from its register
    mv   s5, a0             # gen_declare: cluster lives in this register
for_271:
    blt s3, s5, endfor_272  # gen_branch_false: jump when <= is false
    la   t0, fat32_constants.FAT_ENTRY_BYTES# gen_field: the address of fat32_constants.FAT_ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FAT_ENTRY_BYTES
    mul  s6, s5, a0         # gen_binary: left * right
    la   t0, fat32.fat_start_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 76(sp)         # gen_binary: keep the left side of +
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    div  a0, s6, a0         # gen_binary: left / right
    lw   t0, 76(sp)         # gen_binary: get the left side of + back
    add  s7, t0, a0         # gen_binary: left + right
    beq s7, s4, next_275    # gen_branch_false: jump when != is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 84(sp)         # gen_call: keep input 1
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 88(sp)         # gen_call: keep input 1
    mv   a0, s7             # gen_value: fat_block from its register
    sw   a0, 92(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 96(sp)         # gen_call: keep input 3
    lw   a0, 88(sp)         # gen_call: input 1 into a0
    lw   a1, 92(sp)         # gen_call: input 2 into a1
    lw   a2, 96(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s8, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s8, a0, next_277    # gen_branch_false: jump when != is false
    mv   a0, s8             # gen_value: result from its register
    j    fat32.free_cluster_end# gen_return: go to the end of the function
    j    endif_276          # gen_if: done so skip the other branches
next_277:
endif_276:
    mv   a0, s7             # gen_value: fat_block from its register
    mv   s4, a0             # gen_assign: keep it in loaded
    j    endif_274          # gen_if: done so skip the other branches
next_275:
endif_274:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    rem  a0, s6, a0         # gen_binary: what is left over after left / right
    sw   a0, 104(sp)        # gen_call: keep input 1
    lw   a0, 104(sp)        # gen_call: input 1 into a0
    call fat32.read32       # gen_call: the answer comes back in a0
    sw   a0, 108(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.CLUSTER_BITS# gen_field: the address of fat32_constants.CLUSTER_BITS
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_BITS
    lw   t0, 108(sp)        # gen_binary: get the left side of AND back
    and  s8, t0, a0         # gen_binary: keep the bits that are 1 in both
    la   t0, fat32_constants.FREE_CLUSTER# gen_field: the address of fat32_constants.FREE_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FREE_CLUSTER
    bne s8, a0, next_279    # gen_branch_false: jump when == is false
    lw   a0, 52(sp)         # gen_value: load answer
    sw   a0, 116(sp)        # gen_assign_follow: keep the address
    mv   a0, s5             # gen_value: cluster from its register
    lw   t0, 116(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.free_cluster_end# gen_return: go to the end of the function
    j    endif_278          # gen_if: done so skip the other branches
next_279:
endif_278:
step_273:
    addi s5, s5, 1          # gen_register_addi: add straight from the register
    j    for_271            # gen_for: go check again
endfor_272:
    la   t0, fat32_constants.NO_ROOM# gen_field: the address of fat32_constants.NO_ROOM
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NO_ROOM
    j    fat32.free_cluster_end# gen_return: go to the end of the function
fat32.free_cluster_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 268(sp)        # gen_function: load the return address back
    addi sp, sp, 272        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.free_chain
fat32.free_chain:
    addi sp, sp, -160       # gen_function: take the stack chunk
    sw   ra, 156(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input first lives in this register
    mv   a0, s2             # gen_value: first from its register
    mv   s3, a0             # gen_declare: cluster lives in this register
while_280:
    la   t0, fat32_constants.FIRST_CLUSTER# gen_field: the address of fat32_constants.FIRST_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FIRST_CLUSTER
    slt  a0, s3, a0         # gen_binary: 1 if left < right
    xori a0, a0, 1          # gen_binary: flip it so 1 if left >= right
    beqz a0, skip_282       # gen_binary: left is false so the right side of and is skipped
    la   t0, fat32_constants.END_OF_CHAIN# gen_field: the address of fat32_constants.END_OF_CHAIN
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_CHAIN
    slt  a0, s3, a0         # gen_binary: 1 if left < right
skip_282:
    beqz a0, endwhile_281   # gen_branch_false: false so jump
    li   a0, 0              # gen_value: the number 0
    sw   a0, 36(sp)         # gen_declare: store it in next
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 40(sp)         # gen_call: keep input 1
    mv   a0, s3             # gen_value: cluster from its register
    sw   a0, 44(sp)         # gen_call: keep input 2
    addi a0, sp, 36         # gen_unary: the address of next
    sw   a0, 48(sp)         # gen_call: keep input 3
    lw   a0, 40(sp)         # gen_call: input 1 into a0
    lw   a1, 44(sp)         # gen_call: input 2 into a1
    lw   a2, 48(sp)         # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_284    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: result from its register
    j    fat32.free_chain_end# gen_return: go to the end of the function
    j    endif_283          # gen_if: done so skip the other branches
next_284:
endif_283:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 56(sp)         # gen_call: keep input 1
    mv   a0, s3             # gen_value: cluster from its register
    sw   a0, 60(sp)         # gen_call: keep input 2
    la   t0, fat32_constants.FREE_CLUSTER# gen_field: the address of fat32_constants.FREE_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FREE_CLUSTER
    sw   a0, 64(sp)         # gen_call: keep input 3
    lw   a0, 56(sp)         # gen_call: input 1 into a0
    lw   a1, 60(sp)         # gen_call: input 2 into a1
    lw   a2, 64(sp)         # gen_call: input 3 into a2
    call fat32.set_fat_entry# gen_call: the answer comes back in a0
    mv   s4, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_286    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: result from its register
    j    fat32.free_chain_end# gen_return: go to the end of the function
    j    endif_285          # gen_if: done so skip the other branches
next_286:
endif_285:
    lw   a0, 36(sp)         # gen_value: load next
    mv   s3, a0             # gen_assign: keep it in cluster
    j    while_280          # gen_while: go check again
endwhile_281:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.free_chain_end# gen_return: go to the end of the function
fat32.free_chain_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   ra, 156(sp)        # gen_function: load the return address back
    addi sp, sp, 160        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write_chain
fat32.write_chain:
    addi sp, sp, -496       # gen_function: take the stack chunk
    sw   ra, 492(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a1, 48(sp)         # gen_function: store the input src
    mv   s2, a2             # gen_function: the input size lives in this register
    sw   a3, 56(sp)         # gen_function: store the input first
    lw   a0, 56(sp)         # gen_value: load first
    sw   a0, 60(sp)         # gen_assign_follow: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 60(sp)         # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_declare: previous lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: done lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    mv   s5, a0             # gen_declare: result lives in this register
    la   t0, fat32_constants.FIRST_CLUSTER# gen_field: the address of fat32_constants.FIRST_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FIRST_CLUSTER
    mv   s6, a0             # gen_declare: search_from lives in this register
while_287:
    bge s4, s2, endwhile_288# gen_branch_false: jump when < is false
    li   a0, 0              # gen_value: the number 0
    sw   a0, 80(sp)         # gen_declare: store it in cluster
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 84(sp)         # gen_call: keep input 1
    mv   a0, s6             # gen_value: search_from from its register
    sw   a0, 88(sp)         # gen_call: keep input 2
    addi a0, sp, 80         # gen_unary: the address of cluster
    sw   a0, 92(sp)         # gen_call: keep input 3
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    lw   a1, 88(sp)         # gen_call: input 2 into a1
    lw   a2, 92(sp)         # gen_call: input 3 into a2
    call fat32.free_cluster # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_290    # gen_branch_false: jump when != is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 96(sp)         # gen_call: keep input 1
    lw   a0, 56(sp)         # gen_value: load first
    lw   a0, 0(a0)          # gen_follow: load what the address points to
    sw   a0, 100(sp)        # gen_call: keep input 2
    lw   a0, 96(sp)         # gen_call: input 1 into a0
    lw   a1, 100(sp)        # gen_call: input 2 into a1
    call fat32.free_chain   # gen_call: the answer comes back in a0
    lw   a0, 56(sp)         # gen_value: load first
    sw   a0, 104(sp)        # gen_assign_follow: keep the address
    li   a0, 0              # gen_value: the number 0
    lw   t0, 104(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    mv   a0, s5             # gen_value: result from its register
    j    fat32.write_chain_end# gen_return: go to the end of the function
    j    endif_289          # gen_if: done so skip the other branches
next_290:
endif_289:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 108(sp)        # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_value: load cluster
    sw   a0, 112(sp)        # gen_call: keep input 2
    lw   a0, 108(sp)        # gen_call: input 1 into a0
    lw   a1, 112(sp)        # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s7, a0             # gen_declare: block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s8, a0             # gen_declare: b lives in this register
for_291:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    slt  a0, s8, a0         # gen_binary: 1 if left < right
    beqz a0, skip_294       # gen_binary: left is false so the right side of and is skipped
    slt  a0, s4, s2         # gen_binary: 1 if left < right
skip_294:
    beqz a0, endfor_292     # gen_branch_false: false so jump
    li   a0, 0              # gen_value: the number 0
    mv   s9, a0             # gen_declare: i lives in this register
for_295:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s9, a0, endfor_296  # gen_branch_false: jump when < is false
    add  a0, s4, s9         # gen_binary: left + right
    bge a0, s2, next_299    # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s9         # gen_quick_item: the address of the item
    sw   a0, 128(sp)        # gen_assign_index: keep the address
    lw   a0, 48(sp)         # gen_value: load src
    sw   a0, 132(sp)        # gen_address: keep where item 0 is
    add  a0, s4, s9         # gen_binary: left + right
    lw   t0, 132(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    lw   t0, 128(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    j    endif_298          # gen_if: done so skip the other branches
next_299:
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s9         # gen_quick_item: the address of the item
    sw   a0, 136(sp)        # gen_assign_index: keep the address
    li   a0, 0              # gen_value: the number 0
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 136(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
endif_298:
step_297:
    addi s9, s9, 1          # gen_register_addi: add straight from the register
    j    for_295            # gen_for: go check again
endfor_296:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 140(sp)        # gen_call: keep input 1
    lw   a0, 140(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 144(sp)        # gen_call: keep input 1
    add  a0, s7, s8         # gen_binary: left + right
    sw   a0, 148(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 152(sp)        # gen_call: keep input 3
    lw   a0, 144(sp)        # gen_call: input 1 into a0
    lw   a1, 148(sp)        # gen_call: input 2 into a1
    lw   a2, 152(sp)        # gen_call: input 3 into a2
    call card.write_block   # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_301    # gen_branch_false: jump when != is false
    mv   a0, s5             # gen_value: result from its register
    j    fat32.write_chain_end# gen_return: go to the end of the function
    j    endif_300          # gen_if: done so skip the other branches
next_301:
endif_300:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    add  s4, s4, a0         # gen_binary: left + right
step_293:
    addi s8, s8, 1          # gen_register_addi: add straight from the register
    j    for_291            # gen_for: go check again
endfor_292:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 156(sp)        # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_value: load cluster
    sw   a0, 160(sp)        # gen_call: keep input 2
    la   t0, fat32_constants.CHAIN_END_MARK# gen_field: the address of fat32_constants.CHAIN_END_MARK
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CHAIN_END_MARK
    sw   a0, 164(sp)        # gen_call: keep input 3
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    lw   a1, 160(sp)        # gen_call: input 2 into a1
    lw   a2, 164(sp)        # gen_call: input 3 into a2
    call fat32.set_fat_entry# gen_call: the answer comes back in a0
    mv   s5, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_303    # gen_branch_false: jump when != is false
    mv   a0, s5             # gen_value: result from its register
    j    fat32.write_chain_end# gen_return: go to the end of the function
    j    endif_302          # gen_if: done so skip the other branches
next_303:
endif_302:
    li   a0, 0              # gen_value: the number 0
    bne s3, a0, next_305    # gen_branch_false: jump when == is false
    lw   a0, 56(sp)         # gen_value: load first
    sw   a0, 168(sp)        # gen_assign_follow: keep the address
    lw   a0, 80(sp)         # gen_value: load cluster
    lw   t0, 168(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    j    endif_304          # gen_if: done so skip the other branches
next_305:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 172(sp)        # gen_call: keep input 1
    mv   a0, s3             # gen_value: previous from its register
    sw   a0, 176(sp)        # gen_call: keep input 2
    lw   a0, 80(sp)         # gen_value: load cluster
    sw   a0, 180(sp)        # gen_call: keep input 3
    lw   a0, 172(sp)        # gen_call: input 1 into a0
    lw   a1, 176(sp)        # gen_call: input 2 into a1
    lw   a2, 180(sp)        # gen_call: input 3 into a2
    call fat32.set_fat_entry# gen_call: the answer comes back in a0
    mv   s5, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_307    # gen_branch_false: jump when != is false
    mv   a0, s5             # gen_value: result from its register
    j    fat32.write_chain_end# gen_return: go to the end of the function
    j    endif_306          # gen_if: done so skip the other branches
next_307:
endif_306:
endif_304:
    lw   a0, 80(sp)         # gen_value: load cluster
    mv   s3, a0             # gen_assign: keep it in previous
    lw   a0, 80(sp)         # gen_value: load cluster
    mv   t0, a0             # gen_binary: keep the left side of + in t0
    li   a0, 1              # gen_value: the number 1
    add  s6, t0, a0         # gen_binary: left + right
    j    while_287          # gen_while: go check again
endwhile_288:
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.write_chain_end# gen_return: go to the end of the function
fat32.write_chain_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 492(sp)        # gen_function: load the return address back
    addi sp, sp, 496        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.find_open_spot
fat32.find_open_spot:
    addi sp, sp, -320       # gen_function: take the stack chunk
    sw   ra, 316(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input folder lives in this register
    sw   a2, 48(sp)         # gen_function: store the input block
    sw   a3, 52(sp)         # gen_function: store the input at
    mv   a0, s2             # gen_value: folder from its register
    sw   a0, 56(sp)         # gen_declare: store it in cluster
while_308:
    lw   a0, 56(sp)         # gen_value: load cluster
    sw   a0, 60(sp)         # gen_binary: keep the left side of <
    la   t0, fat32_constants.END_OF_CHAIN# gen_field: the address of fat32_constants.END_OF_CHAIN
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_CHAIN
    lw   t0, 60(sp)         # gen_binary: get the left side of < back
    bge t0, a0, endwhile_309# gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 64(sp)         # gen_call: keep input 1
    lw   a0, 56(sp)         # gen_value: load cluster
    sw   a0, 68(sp)         # gen_call: keep input 2
    lw   a0, 64(sp)         # gen_call: input 1 into a0
    lw   a1, 68(sp)         # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s3, a0             # gen_declare: first_block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: b lives in this register
for_310:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s4, a0, endfor_311  # gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 84(sp)         # gen_call: keep input 1
    add  a0, s3, s4         # gen_binary: left + right
    sw   a0, 88(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 92(sp)         # gen_call: keep input 3
    lw   a0, 84(sp)         # gen_call: input 1 into a0
    lw   a1, 88(sp)         # gen_call: input 2 into a1
    lw   a2, 92(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s5, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s5, a0, next_314    # gen_branch_false: jump when != is false
    mv   a0, s5             # gen_value: result from its register
    j    fat32.find_open_spot_end# gen_return: go to the end of the function
    j    endif_313          # gen_if: done so skip the other branches
next_314:
endif_313:
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: entry lives in this register
for_315:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s6, a0, endfor_316  # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s6         # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s7, a0             # gen_declare: mark lives in this register
    la   t0, fat32_constants.END_OF_FOLDER# gen_field: the address of fat32_constants.END_OF_FOLDER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_FOLDER
    sub  a0, s7, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    bnez a0, skip_320       # gen_binary: left is true so the right side of or is skipped
    la   t0, fat32_constants.DELETED# gen_field: the address of fat32_constants.DELETED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DELETED
    sub  a0, s7, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_320:
    beqz a0, next_319       # gen_branch_false: false so jump
    lw   a0, 48(sp)         # gen_value: load block
    sw   a0, 108(sp)        # gen_assign_follow: keep the address
    add  a0, s3, s4         # gen_binary: left + right
    lw   t0, 108(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    lw   a0, 52(sp)         # gen_value: load at
    sw   a0, 112(sp)        # gen_assign_follow: keep the address
    mv   a0, s6             # gen_value: entry from its register
    lw   t0, 112(sp)        # gen_assign_follow: the address back into t0
    sw   a0, 0(t0)          # gen_assign_follow: store it at the address
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    j    fat32.find_open_spot_end# gen_return: go to the end of the function
    j    endif_318          # gen_if: done so skip the other branches
next_319:
endif_318:
step_317:
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    add  s6, s6, a0         # gen_binary: left + right
    j    for_315            # gen_for: go check again
endfor_316:
step_312:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_310            # gen_for: go check again
endfor_311:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 116(sp)        # gen_call: keep input 1
    lw   a0, 56(sp)         # gen_value: load cluster
    sw   a0, 120(sp)        # gen_call: keep input 2
    addi a0, sp, 56         # gen_unary: the address of cluster
    sw   a0, 124(sp)        # gen_call: keep input 3
    lw   a0, 116(sp)        # gen_call: input 1 into a0
    lw   a1, 120(sp)        # gen_call: input 2 into a1
    lw   a2, 124(sp)        # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: chain_result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s4, a0, next_322    # gen_branch_false: jump when != is false
    mv   a0, s4             # gen_value: chain_result from its register
    j    fat32.find_open_spot_end# gen_return: go to the end of the function
    j    endif_321          # gen_if: done so skip the other branches
next_322:
endif_321:
    j    while_308          # gen_while: go check again
endwhile_309:
    la   t0, fat32_constants.FOLDER_FULL# gen_field: the address of fat32_constants.FOLDER_FULL
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_FULL
    j    fat32.find_open_spot_end# gen_return: go to the end of the function
fat32.find_open_spot_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   ra, 316(sp)        # gen_function: load the return address back
    addi sp, sp, 320        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write_entry
fat32.write_entry:
    addi sp, sp, -400       # gen_function: take the stack chunk
    sw   ra, 396(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    sw   s8, 28(sp)         # gen_function: save the callers s8
    sw   s9, 32(sp)         # gen_function: save the callers s9
    sw   s10, 36(sp)        # gen_function: save the callers s10
    sw   s11, 40(sp)        # gen_function: save the callers s11
    mv   s1, a0             # gen_function: the input which lives in this register
    mv   s2, a1             # gen_function: the input block lives in this register
    mv   s3, a2             # gen_function: the input at lives in this register
    mv   s4, a3             # gen_function: the input first lives in this register
    mv   s5, a4             # gen_function: the input size lives in this register
    mv   s6, a5             # gen_function: the input attributes lives in this register
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 68(sp)         # gen_call: keep input 1
    lw   a0, 68(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 72(sp)         # gen_call: keep input 1
    mv   a0, s2             # gen_value: block from its register
    sw   a0, 76(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 80(sp)         # gen_call: keep input 3
    lw   a0, 72(sp)         # gen_call: input 1 into a0
    lw   a1, 76(sp)         # gen_call: input 2 into a1
    lw   a2, 80(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    mv   s7, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s7, a0, next_324    # gen_branch_false: jump when != is false
    mv   a0, s7             # gen_value: result from its register
    j    fat32.write_entry_end# gen_return: go to the end of the function
    j    endif_323          # gen_if: done so skip the other branches
next_324:
endif_323:
    li   a0, 0              # gen_value: the number 0
    mv   s8, a0             # gen_declare: i lives in this register
for_325:
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    bge s8, a0, endfor_326  # gen_branch_false: jump when < is false
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 92(sp)         # gen_address: keep where item 0 is
    add  a0, s3, s8         # gen_binary: left + right
    lw   t0, 92(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 96(sp)         # gen_assign_index: keep the address
    li   a0, 0              # gen_value: the number 0
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 96(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_327:
    addi s8, s8, 1          # gen_register_addi: add straight from the register
    j    for_325            # gen_for: go check again
endfor_326:
    li   a0, 0              # gen_value: the number 0
    mv   s8, a0             # gen_declare: i lives in this register
for_328:
    la   t0, fat32_constants.NAME_BYTES# gen_field: the address of fat32_constants.NAME_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_BYTES
    bge s8, a0, endfor_329  # gen_branch_false: jump when < is false
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 104(sp)        # gen_address: keep where item 0 is
    add  a0, s3, s8         # gen_binary: left + right
    lw   t0, 104(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 108(sp)        # gen_assign_index: keep the address
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    add  a0, t0, s8         # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    lw   t0, 108(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_330:
    addi s8, s8, 1          # gen_register_addi: add straight from the register
    j    for_328            # gen_for: go check again
endfor_329:
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 112(sp)        # gen_address: keep where item 0 is
    la   t0, fat32_constants.ATTRIBUTES_AT# gen_field: the address of fat32_constants.ATTRIBUTES_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ATTRIBUTES_AT
    add  a0, s3, a0         # gen_binary: left + right
    lw   t0, 112(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 116(sp)        # gen_assign_index: keep the address
    mv   a0, s6             # gen_value: attributes from its register
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 116(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    la   t0, fat32_constants.CLUSTER_HIGH_AT# gen_field: the address of fat32_constants.CLUSTER_HIGH_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_HIGH_AT
    add  a0, s3, a0         # gen_binary: left + right
    sw   a0, 120(sp)        # gen_call: keep input 1
    li   a0, 16             # gen_value: the number 16
    sra  a0, s4, a0         # gen_binary: move the bits of left down and keep the sign
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 124(sp)        # gen_call: keep input 2
    lw   a0, 120(sp)        # gen_call: input 1 into a0
    lw   a1, 124(sp)        # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
    la   t0, fat32_constants.CLUSTER_LOW_AT# gen_field: the address of fat32_constants.CLUSTER_LOW_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_LOW_AT
    add  a0, s3, a0         # gen_binary: left + right
    sw   a0, 128(sp)        # gen_call: keep input 1
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, s4, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 132(sp)        # gen_call: keep input 2
    lw   a0, 128(sp)        # gen_call: input 1 into a0
    lw   a1, 132(sp)        # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
    la   t0, fat32_constants.SIZE_AT# gen_field: the address of fat32_constants.SIZE_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SIZE_AT
    add  a0, s3, a0         # gen_binary: left + right
    sw   a0, 136(sp)        # gen_call: keep input 1
    mv   a0, s5             # gen_value: size from its register
    sw   a0, 140(sp)        # gen_call: keep input 2
    lw   a0, 136(sp)        # gen_call: input 1 into a0
    lw   a1, 140(sp)        # gen_call: input 2 into a1
    call fat32.write32      # gen_call: the answer comes back in a0
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 144(sp)        # gen_call: keep input 1
    lw   a0, 144(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 148(sp)        # gen_call: keep input 1
    mv   a0, s2             # gen_value: block from its register
    sw   a0, 152(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 156(sp)        # gen_call: keep input 3
    lw   a0, 148(sp)        # gen_call: input 1 into a0
    lw   a1, 152(sp)        # gen_call: input 2 into a1
    lw   a2, 156(sp)        # gen_call: input 3 into a2
    call card.write_block   # gen_call: the answer comes back in a0
    j    fat32.write_entry_end# gen_return: go to the end of the function
fat32.write_entry_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   s8, 28(sp)         # gen_function: give the caller s8 back
    lw   s9, 32(sp)         # gen_function: give the caller s9 back
    lw   s10, 36(sp)        # gen_function: give the caller s10 back
    lw   s11, 40(sp)        # gen_function: give the caller s11 back
    lw   ra, 396(sp)        # gen_function: load the return address back
    addi sp, sp, 400        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write
fat32.write:
    addi sp, sp, -480       # gen_function: take the stack chunk
    sw   ra, 476(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a2, 8(sp)          # gen_function: store the low half of the input path
    sw   a3, 12(sp)         # gen_function: store the high half of the input path
    sw   a4, 16(sp)         # gen_function: store the input src
    sw   a5, 20(sp)         # gen_function: store the input size
    li   a0, 0              # gen_value: the number 0
    sw   a0, 24(sp)         # gen_declare: store it in folder
    li   a0, 0              # gen_value: the number 0
    sw   a0, 28(sp)         # gen_declare: store it in name_start
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 36(sp)         # gen_call: keep the low half of input 2
    sw   a1, 40(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 24         # gen_unary: the address of folder
    sw   a0, 44(sp)         # gen_call: keep input 3
    addi a0, sp, 28         # gen_unary: the address of name_start
    sw   a0, 48(sp)         # gen_call: keep input 4
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    lw   a2, 36(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 40(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 44(sp)         # gen_call: input 3 into a4
    lw   a5, 48(sp)         # gen_call: input 4 into a5
    call fat32.parent_folder# gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_declare: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 56(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 56(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_332    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_331          # gen_if: done so skip the other branches
next_332:
endif_331:
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 60(sp)         # gen_call: keep the low half of input 1
    sw   a1, 64(sp)         # gen_call: keep the high half of input 1
    lw   a0, 28(sp)         # gen_value: load name_start
    sw   a0, 68(sp)         # gen_call: keep input 2
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    sw   a0, 72(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 76(sp)         # gen_call: keep input 4
    lw   a0, 60(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 64(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 68(sp)         # gen_call: input 2 into a2
    lw   a3, 72(sp)         # gen_call: input 3 into a3
    lw   a4, 76(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 80(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 80(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_334    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_333          # gen_if: done so skip the other branches
next_334:
endif_333:
    addi t0, sp, 84         # gen_zero_bytes: where old starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_335:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_335   # gen_zero_bytes: again until the end
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 104(sp)        # gen_call: keep input 1
    lw   a0, 24(sp)         # gen_value: load folder
    sw   a0, 108(sp)        # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 112(sp)        # gen_call: keep input 3
    addi a0, sp, 84         # gen_unary: the address of old
    sw   a0, 116(sp)        # gen_call: keep input 4
    lw   a0, 104(sp)        # gen_call: input 1 into a0
    lw   a1, 108(sp)        # gen_call: input 2 into a1
    lw   a2, 112(sp)        # gen_call: input 3 into a2
    lw   a3, 116(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    li   a0, 0              # gen_value: the number 0
    sw   a0, 120(sp)        # gen_declare: store it in old_first
    li   a0, 0              # gen_value: the number 0
    sw   a0, 124(sp)        # gen_declare: store it in block
    li   a0, 0              # gen_value: the number 0
    sw   a0, 128(sp)        # gen_declare: store it in at
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 132(sp)        # gen_binary: keep the left side of ==
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 132(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_337    # gen_branch_false: jump when == is false
    lw   a0, 92(sp)         # gen_field: load the field attributes
    sw   a0, 136(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    lw   t0, 136(sp)        # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_339    # gen_branch_false: jump when != is false
    la   t0, fat32_constants.NOT_A_FILE# gen_field: the address of fat32_constants.NOT_A_FILE
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_A_FILE
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_338          # gen_if: done so skip the other branches
next_339:
endif_338:
    lw   a0, 96(sp)         # gen_field: load the field block
    sw   a0, 124(sp)        # gen_assign: store it in block
    lw   a0, 100(sp)        # gen_field: load the field at
    sw   a0, 128(sp)        # gen_assign: store it in at
    lw   a0, 84(sp)         # gen_field: load the field first
    sw   a0, 120(sp)        # gen_assign: store it in old_first
    j    endif_336          # gen_if: done so skip the other branches
next_337:
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 140(sp)        # gen_binary: keep the left side of ==
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    lw   t0, 140(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_340    # gen_branch_false: jump when == is false
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 144(sp)        # gen_call: keep input 1
    lw   a0, 24(sp)         # gen_value: load folder
    sw   a0, 148(sp)        # gen_call: keep input 2
    addi a0, sp, 124        # gen_unary: the address of block
    sw   a0, 152(sp)        # gen_call: keep input 3
    addi a0, sp, 128        # gen_unary: the address of at
    sw   a0, 156(sp)        # gen_call: keep input 4
    lw   a0, 144(sp)        # gen_call: input 1 into a0
    lw   a1, 148(sp)        # gen_call: input 2 into a1
    lw   a2, 152(sp)        # gen_call: input 3 into a2
    lw   a3, 156(sp)        # gen_call: input 4 into a3
    call fat32.find_open_spot# gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 160(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 160(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_342    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_341          # gen_if: done so skip the other branches
next_342:
endif_341:
    li   a0, 0              # gen_value: the number 0
    sw   a0, 120(sp)        # gen_assign: store it in old_first
    j    endif_336          # gen_if: done so skip the other branches
next_340:
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
endif_336:
    li   a0, 0              # gen_value: the number 0
    sw   a0, 164(sp)        # gen_declare: store it in first
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 168(sp)        # gen_call: keep input 1
    lw   a0, 16(sp)         # gen_value: load src
    sw   a0, 172(sp)        # gen_call: keep input 2
    lw   a0, 20(sp)         # gen_value: load size
    sw   a0, 176(sp)        # gen_call: keep input 3
    addi a0, sp, 164        # gen_unary: the address of first
    sw   a0, 180(sp)        # gen_call: keep input 4
    lw   a0, 168(sp)        # gen_call: input 1 into a0
    lw   a1, 172(sp)        # gen_call: input 2 into a1
    lw   a2, 176(sp)        # gen_call: input 3 into a2
    lw   a3, 180(sp)        # gen_call: input 4 into a3
    call fat32.write_chain  # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 184(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 184(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_344    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_343          # gen_if: done so skip the other branches
next_344:
endif_343:
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 188(sp)        # gen_call: keep input 1
    lw   a0, 124(sp)        # gen_value: load block
    sw   a0, 192(sp)        # gen_call: keep input 2
    lw   a0, 128(sp)        # gen_value: load at
    sw   a0, 196(sp)        # gen_call: keep input 3
    lw   a0, 164(sp)        # gen_value: load first
    sw   a0, 200(sp)        # gen_call: keep input 4
    lw   a0, 20(sp)         # gen_value: load size
    sw   a0, 204(sp)        # gen_call: keep input 5
    la   t0, fat32_constants.FILE_ATTRIBUTES# gen_field: the address of fat32_constants.FILE_ATTRIBUTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FILE_ATTRIBUTES
    sw   a0, 208(sp)        # gen_call: keep input 6
    lw   a0, 188(sp)        # gen_call: input 1 into a0
    lw   a1, 192(sp)        # gen_call: input 2 into a1
    lw   a2, 196(sp)        # gen_call: input 3 into a2
    lw   a3, 200(sp)        # gen_call: input 4 into a3
    lw   a4, 204(sp)        # gen_call: input 5 into a4
    lw   a5, 208(sp)        # gen_call: input 6 into a5
    call fat32.write_entry  # gen_call: the answer comes back in a0
    sw   a0, 52(sp)         # gen_assign: store it in result
    lw   a0, 52(sp)         # gen_value: load result
    sw   a0, 212(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 212(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_346    # gen_branch_false: jump when != is false
    lw   a0, 52(sp)         # gen_value: load result
    j    fat32.write_end    # gen_return: go to the end of the function
    j    endif_345          # gen_if: done so skip the other branches
next_346:
endif_345:
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 216(sp)        # gen_call: keep input 1
    lw   a0, 120(sp)        # gen_value: load old_first
    sw   a0, 220(sp)        # gen_call: keep input 2
    lw   a0, 216(sp)        # gen_call: input 1 into a0
    lw   a1, 220(sp)        # gen_call: input 2 into a1
    call fat32.free_chain   # gen_call: the answer comes back in a0
    j    fat32.write_end    # gen_return: go to the end of the function
fat32.write_end:
    lw   ra, 476(sp)        # gen_function: load the return address back
    addi sp, sp, 480        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.folder_exists
fat32.folder_exists:
    addi sp, sp, -240       # gen_function: take the stack chunk
    sw   ra, 236(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a2, 8(sp)          # gen_function: store the low half of the input path
    sw   a3, 12(sp)         # gen_function: store the high half of the input path
    li   a0, 0              # gen_value: the number 0
    sw   a0, 16(sp)         # gen_declare: store it in folder
    li   a0, 0              # gen_value: the number 0
    sw   a0, 20(sp)         # gen_declare: store it in name_start
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 24(sp)         # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 28(sp)         # gen_call: keep the low half of input 2
    sw   a1, 32(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 16         # gen_unary: the address of folder
    sw   a0, 36(sp)         # gen_call: keep input 3
    addi a0, sp, 20         # gen_unary: the address of name_start
    sw   a0, 40(sp)         # gen_call: keep input 4
    lw   a0, 24(sp)         # gen_call: input 1 into a0
    lw   a2, 28(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 32(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 36(sp)         # gen_call: input 3 into a4
    lw   a5, 40(sp)         # gen_call: input 4 into a5
    call fat32.parent_folder# gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 44(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_348    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_exists_end# gen_return: go to the end of the function
    j    endif_347          # gen_if: done so skip the other branches
next_348:
endif_347:
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 48(sp)         # gen_call: keep the low half of input 1
    sw   a1, 52(sp)         # gen_call: keep the high half of input 1
    lw   a0, 20(sp)         # gen_value: load name_start
    sw   a0, 56(sp)         # gen_call: keep input 2
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    sw   a0, 60(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 64(sp)         # gen_call: keep input 4
    lw   a0, 48(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 52(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 56(sp)         # gen_call: input 2 into a2
    lw   a3, 60(sp)         # gen_call: input 3 into a3
    lw   a4, 64(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    sw   a0, 68(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 68(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_350    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_exists_end# gen_return: go to the end of the function
    j    endif_349          # gen_if: done so skip the other branches
next_350:
endif_349:
    addi t0, sp, 72         # gen_zero_bytes: where found starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_351:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_351   # gen_zero_bytes: again until the end
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 92(sp)         # gen_call: keep input 1
    lw   a0, 16(sp)         # gen_value: load folder
    sw   a0, 96(sp)         # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 100(sp)        # gen_call: keep input 3
    addi a0, sp, 72         # gen_unary: the address of found
    sw   a0, 104(sp)        # gen_call: keep input 4
    lw   a0, 92(sp)         # gen_call: input 1 into a0
    lw   a1, 96(sp)         # gen_call: input 2 into a1
    lw   a2, 100(sp)        # gen_call: input 3 into a2
    lw   a3, 104(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    sw   a0, 108(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 108(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_353    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_exists_end# gen_return: go to the end of the function
    j    endif_352          # gen_if: done so skip the other branches
next_353:
endif_352:
    lw   a0, 80(sp)         # gen_field: load the field attributes
    sw   a0, 112(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    lw   t0, 112(sp)        # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    sub  a0, t0, a0         # gen_binary: left - right
    snez a0, a0             # gen_binary: 1 if that was not 0 so left != right
    j    fat32.folder_exists_end# gen_return: go to the end of the function
fat32.folder_exists_end:
    lw   ra, 236(sp)        # gen_function: load the return address back
    addi sp, sp, 240        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.write_dot_entry
fat32.write_dot_entry:
    addi sp, sp, -224       # gen_function: take the stack chunk
    sw   ra, 220(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    mv   s1, a0             # gen_function: the input at lives in this register
    mv   s2, a1             # gen_function: the input dots lives in this register
    mv   s3, a2             # gen_function: the input cluster lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: i lives in this register
for_354:
    la   t0, fat32_constants.NAME_BYTES# gen_field: the address of fat32_constants.NAME_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NAME_BYTES
    bge s4, a0, endfor_355  # gen_branch_false: jump when < is false
    bge s4, s2, next_358    # gen_branch_false: jump when < is false
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 44(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s4         # gen_binary: left + right
    lw   t0, 44(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 48(sp)         # gen_assign_index: keep the address
    la   t0, fat32_constants.DOT_CHAR# gen_field: the address of fat32_constants.DOT_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DOT_CHAR
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 48(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    j    endif_357          # gen_if: done so skip the other branches
next_358:
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 52(sp)         # gen_address: keep where item 0 is
    add  a0, s1, s4         # gen_binary: left + right
    lw   t0, 52(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 56(sp)         # gen_assign_index: keep the address
    la   t0, fat32_constants.SPACE_CHAR# gen_field: the address of fat32_constants.SPACE_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.SPACE_CHAR
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 56(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
endif_357:
step_356:
    addi s4, s4, 1          # gen_register_addi: add straight from the register
    j    for_354            # gen_for: go check again
endfor_355:
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    la   t0, fat32_constants.ATTRIBUTES_AT# gen_field: the address of fat32_constants.ATTRIBUTES_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ATTRIBUTES_AT
    add  a0, s1, a0         # gen_binary: left + right
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 64(sp)         # gen_assign_index: keep the address
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 64(sp)         # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    la   t0, fat32_constants.CLUSTER_HIGH_AT# gen_field: the address of fat32_constants.CLUSTER_HIGH_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_HIGH_AT
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 68(sp)         # gen_call: keep input 1
    li   a0, 16             # gen_value: the number 16
    sra  a0, s3, a0         # gen_binary: move the bits of left down and keep the sign
    mv   t0, a0             # gen_binary: keep the left side of AND in t0
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 72(sp)         # gen_call: keep input 2
    lw   a0, 68(sp)         # gen_call: input 1 into a0
    lw   a1, 72(sp)         # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
    la   t0, fat32_constants.CLUSTER_LOW_AT# gen_field: the address of fat32_constants.CLUSTER_LOW_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CLUSTER_LOW_AT
    add  a0, s1, a0         # gen_binary: left + right
    sw   a0, 76(sp)         # gen_call: keep input 1
    li   a0, 65535          # gen_value: the number 0xFFFF
    and  a0, s3, a0         # gen_binary: keep the bits that are 1 in both
    sw   a0, 80(sp)         # gen_call: keep input 2
    lw   a0, 76(sp)         # gen_call: input 1 into a0
    lw   a1, 80(sp)         # gen_call: input 2 into a1
    call fat32.write16      # gen_call: the answer comes back in a0
fat32.write_dot_entry_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   ra, 220(sp)        # gen_function: load the return address back
    addi sp, sp, 224        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.make_folder
fat32.make_folder:
    addi sp, sp, -688       # gen_function: take the stack chunk
    sw   ra, 684(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a2, 32(sp)         # gen_function: store the low half of the input path
    sw   a3, 36(sp)         # gen_function: store the high half of the input path
    li   a0, 0              # gen_value: the number 0
    sw   a0, 40(sp)         # gen_declare: store it in folder
    li   a0, 0              # gen_value: the number 0
    sw   a0, 44(sp)         # gen_declare: store it in name_start
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 48(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_wide_value: load the low half of path
    lw   a1, 36(sp)         # gen_wide_value: load the high half of path
    sw   a0, 52(sp)         # gen_call: keep the low half of input 2
    sw   a1, 56(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 40         # gen_unary: the address of folder
    sw   a0, 60(sp)         # gen_call: keep input 3
    addi a0, sp, 44         # gen_unary: the address of name_start
    sw   a0, 64(sp)         # gen_call: keep input 4
    lw   a0, 48(sp)         # gen_call: input 1 into a0
    lw   a2, 52(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 56(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 60(sp)         # gen_call: input 3 into a4
    lw   a5, 64(sp)         # gen_call: input 4 into a5
    call fat32.parent_folder# gen_call: the answer comes back in a0
    mv   s2, a0             # gen_declare: result lives in this register
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_360    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_359          # gen_if: done so skip the other branches
next_360:
endif_359:
    lw   a0, 32(sp)         # gen_wide_value: load the low half of path
    lw   a1, 36(sp)         # gen_wide_value: load the high half of path
    sw   a0, 72(sp)         # gen_call: keep the low half of input 1
    sw   a1, 76(sp)         # gen_call: keep the high half of input 1
    lw   a0, 44(sp)         # gen_value: load name_start
    sw   a0, 80(sp)         # gen_call: keep input 2
    lw   a0, 32(sp)         # gen_wide_value: load the low half of path
    lw   a1, 36(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    sw   a0, 84(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 88(sp)         # gen_call: keep input 4
    lw   a0, 72(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 76(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 80(sp)         # gen_call: input 2 into a2
    lw   a3, 84(sp)         # gen_call: input 3 into a3
    lw   a4, 88(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_362    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_361          # gen_if: done so skip the other branches
next_362:
endif_361:
    addi t0, sp, 92         # gen_zero_bytes: where found starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_363:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_363   # gen_zero_bytes: again until the end
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 112(sp)        # gen_call: keep input 1
    lw   a0, 40(sp)         # gen_value: load folder
    sw   a0, 116(sp)        # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 120(sp)        # gen_call: keep input 3
    addi a0, sp, 92         # gen_unary: the address of found
    sw   a0, 124(sp)        # gen_call: keep input 4
    lw   a0, 112(sp)        # gen_call: input 1 into a0
    lw   a1, 116(sp)        # gen_call: input 2 into a1
    lw   a2, 120(sp)        # gen_call: input 3 into a2
    lw   a3, 124(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    bne s2, a0, next_365    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.ALREADY_THERE# gen_field: the address of fat32_constants.ALREADY_THERE
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ALREADY_THERE
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_364          # gen_if: done so skip the other branches
next_365:
endif_364:
    la   t0, fat32_constants.NOT_FOUND# gen_field: the address of fat32_constants.NOT_FOUND
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_FOUND
    beq s2, a0, next_367    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_366          # gen_if: done so skip the other branches
next_367:
endif_366:
    li   a0, 0              # gen_value: the number 0
    sw   a0, 128(sp)        # gen_declare: store it in block
    li   a0, 0              # gen_value: the number 0
    sw   a0, 132(sp)        # gen_declare: store it in at
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 136(sp)        # gen_call: keep input 1
    lw   a0, 40(sp)         # gen_value: load folder
    sw   a0, 140(sp)        # gen_call: keep input 2
    addi a0, sp, 128        # gen_unary: the address of block
    sw   a0, 144(sp)        # gen_call: keep input 3
    addi a0, sp, 132        # gen_unary: the address of at
    sw   a0, 148(sp)        # gen_call: keep input 4
    lw   a0, 136(sp)        # gen_call: input 1 into a0
    lw   a1, 140(sp)        # gen_call: input 2 into a1
    lw   a2, 144(sp)        # gen_call: input 3 into a2
    lw   a3, 148(sp)        # gen_call: input 4 into a3
    call fat32.find_open_spot# gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_369    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_368          # gen_if: done so skip the other branches
next_369:
endif_368:
    li   a0, 0              # gen_value: the number 0
    sw   a0, 152(sp)        # gen_declare: store it in cluster
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 156(sp)        # gen_call: keep input 1
    la   t0, fat32_constants.FIRST_CLUSTER# gen_field: the address of fat32_constants.FIRST_CLUSTER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FIRST_CLUSTER
    sw   a0, 160(sp)        # gen_call: keep input 2
    addi a0, sp, 152        # gen_unary: the address of cluster
    sw   a0, 164(sp)        # gen_call: keep input 3
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    lw   a1, 160(sp)        # gen_call: input 2 into a1
    lw   a2, 164(sp)        # gen_call: input 3 into a2
    call fat32.free_cluster # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_371    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_370          # gen_if: done so skip the other branches
next_371:
endif_370:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 168(sp)        # gen_call: keep input 1
    lw   a0, 152(sp)        # gen_value: load cluster
    sw   a0, 172(sp)        # gen_call: keep input 2
    la   t0, fat32_constants.CHAIN_END_MARK# gen_field: the address of fat32_constants.CHAIN_END_MARK
    lw   a0, 0(t0)          # gen_field: load fat32_constants.CHAIN_END_MARK
    sw   a0, 176(sp)        # gen_call: keep input 3
    lw   a0, 168(sp)        # gen_call: input 1 into a0
    lw   a1, 172(sp)        # gen_call: input 2 into a1
    lw   a2, 176(sp)        # gen_call: input 3 into a2
    call fat32.set_fat_entry# gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_373    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_372          # gen_if: done so skip the other branches
next_373:
endif_372:
    lw   a0, 40(sp)         # gen_value: load folder
    mv   s3, a0             # gen_declare: parent lives in this register
    lw   a0, 40(sp)         # gen_value: load folder
    sw   a0, 184(sp)        # gen_binary: keep the left side of ==
    la   t0, fat32.root_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    lw   t0, 184(sp)        # gen_binary: get the left side of == back
    bne t0, a0, next_375    # gen_branch_false: jump when == is false
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_assign: keep it in parent
    j    endif_374          # gen_if: done so skip the other branches
next_375:
endif_374:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 188(sp)        # gen_call: keep input 1
    lw   a0, 152(sp)        # gen_value: load cluster
    sw   a0, 192(sp)        # gen_call: keep input 2
    lw   a0, 188(sp)        # gen_call: input 1 into a0
    lw   a1, 192(sp)        # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s4, a0             # gen_declare: first_block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s5, a0             # gen_declare: b lives in this register
for_376:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s5, a0, endfor_377  # gen_branch_false: jump when < is false
    li   a0, 0              # gen_value: the number 0
    mv   s6, a0             # gen_declare: i lives in this register
for_379:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s6, a0, endfor_380  # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s6         # gen_quick_item: the address of the item
    sw   a0, 208(sp)        # gen_assign_index: keep the address
    li   a0, 0              # gen_value: the number 0
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 208(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
step_381:
    addi s6, s6, 1          # gen_register_addi: add straight from the register
    j    for_379            # gen_for: go check again
endfor_380:
    li   a0, 0              # gen_value: the number 0
    bne s5, a0, next_383    # gen_branch_false: jump when == is false
    li   a0, 0              # gen_value: the number 0
    sw   a0, 212(sp)        # gen_call: keep input 1
    li   a0, 1              # gen_value: the number 1
    sw   a0, 216(sp)        # gen_call: keep input 2
    lw   a0, 152(sp)        # gen_value: load cluster
    sw   a0, 220(sp)        # gen_call: keep input 3
    lw   a0, 212(sp)        # gen_call: input 1 into a0
    lw   a1, 216(sp)        # gen_call: input 2 into a1
    lw   a2, 220(sp)        # gen_call: input 3 into a2
    call fat32.write_dot_entry# gen_call: the answer comes back in a0
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    sw   a0, 224(sp)        # gen_call: keep input 1
    li   a0, 2              # gen_value: the number 2
    sw   a0, 228(sp)        # gen_call: keep input 2
    mv   a0, s3             # gen_value: parent from its register
    sw   a0, 232(sp)        # gen_call: keep input 3
    lw   a0, 224(sp)        # gen_call: input 1 into a0
    lw   a1, 228(sp)        # gen_call: input 2 into a1
    lw   a2, 232(sp)        # gen_call: input 3 into a2
    call fat32.write_dot_entry# gen_call: the answer comes back in a0
    j    endif_382          # gen_if: done so skip the other branches
next_383:
endif_382:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 236(sp)        # gen_call: keep input 1
    lw   a0, 236(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 240(sp)        # gen_call: keep input 1
    add  a0, s4, s5         # gen_binary: left + right
    sw   a0, 244(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 248(sp)        # gen_call: keep input 3
    lw   a0, 240(sp)        # gen_call: input 1 into a0
    lw   a1, 244(sp)        # gen_call: input 2 into a1
    lw   a2, 248(sp)        # gen_call: input 3 into a2
    call card.write_block   # gen_call: the answer comes back in a0
    mv   s2, a0             # gen_assign: keep it in result
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    beq s2, a0, next_385    # gen_branch_false: jump when != is false
    mv   a0, s2             # gen_value: result from its register
    j    fat32.make_folder_end# gen_return: go to the end of the function
    j    endif_384          # gen_if: done so skip the other branches
next_385:
endif_384:
step_378:
    addi s5, s5, 1          # gen_register_addi: add straight from the register
    j    for_376            # gen_for: go check again
endfor_377:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 252(sp)        # gen_call: keep input 1
    lw   a0, 128(sp)        # gen_value: load block
    sw   a0, 256(sp)        # gen_call: keep input 2
    lw   a0, 132(sp)        # gen_value: load at
    sw   a0, 260(sp)        # gen_call: keep input 3
    lw   a0, 152(sp)        # gen_value: load cluster
    sw   a0, 264(sp)        # gen_call: keep input 4
    li   a0, 0              # gen_value: the number 0
    sw   a0, 268(sp)        # gen_call: keep input 5
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    sw   a0, 272(sp)        # gen_call: keep input 6
    lw   a0, 252(sp)        # gen_call: input 1 into a0
    lw   a1, 256(sp)        # gen_call: input 2 into a1
    lw   a2, 260(sp)        # gen_call: input 3 into a2
    lw   a3, 264(sp)        # gen_call: input 4 into a3
    lw   a4, 268(sp)        # gen_call: input 5 into a4
    lw   a5, 272(sp)        # gen_call: input 6 into a5
    call fat32.write_entry  # gen_call: the answer comes back in a0
    j    fat32.make_folder_end# gen_return: go to the end of the function
fat32.make_folder_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   ra, 684(sp)        # gen_function: load the return address back
    addi sp, sp, 688        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.folder_is_empty
fat32.folder_is_empty:
    addi sp, sp, -320       # gen_function: take the stack chunk
    sw   ra, 316(sp)        # gen_function: save the return address
    sw   s1, 0(sp)          # gen_function: save the callers s1
    sw   s2, 4(sp)          # gen_function: save the callers s2
    sw   s3, 8(sp)          # gen_function: save the callers s3
    sw   s4, 12(sp)         # gen_function: save the callers s4
    sw   s5, 16(sp)         # gen_function: save the callers s5
    sw   s6, 20(sp)         # gen_function: save the callers s6
    sw   s7, 24(sp)         # gen_function: save the callers s7
    mv   s1, a0             # gen_function: the input which lives in this register
    sw   a1, 32(sp)         # gen_function: store the input cluster
while_386:
    lw   a0, 32(sp)         # gen_value: load cluster
    sw   a0, 36(sp)         # gen_binary: keep the left side of <
    la   t0, fat32_constants.END_OF_CHAIN# gen_field: the address of fat32_constants.END_OF_CHAIN
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_CHAIN
    lw   t0, 36(sp)         # gen_binary: get the left side of < back
    bge t0, a0, endwhile_387# gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 40(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_value: load cluster
    sw   a0, 44(sp)         # gen_call: keep input 2
    lw   a0, 40(sp)         # gen_call: input 1 into a0
    lw   a1, 44(sp)         # gen_call: input 2 into a1
    call fat32.cluster_block# gen_call: the answer comes back in a0
    mv   s2, a0             # gen_declare: block lives in this register
    li   a0, 0              # gen_value: the number 0
    mv   s3, a0             # gen_declare: b lives in this register
for_388:
    la   t0, fat32.blocks_per_cluster_per_card# gen_quick_item: where item 0 is
    slli a0, s1, 2          # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    bge s3, a0, endfor_389  # gen_branch_false: jump when < is false
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 56(sp)         # gen_call: keep input 1
    lw   a0, 56(sp)         # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 60(sp)         # gen_call: keep input 1
    add  a0, s2, s3         # gen_binary: left + right
    sw   a0, 64(sp)         # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 68(sp)         # gen_call: keep input 3
    lw   a0, 60(sp)         # gen_call: input 1 into a0
    lw   a1, 64(sp)         # gen_call: input 2 into a1
    lw   a2, 68(sp)         # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    sw   a0, 72(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 72(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_392    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_is_empty_end# gen_return: go to the end of the function
    j    endif_391          # gen_if: done so skip the other branches
next_392:
endif_391:
    li   a0, 0              # gen_value: the number 0
    mv   s4, a0             # gen_declare: at lives in this register
for_393:
    la   t0, card_constants.BLOCK# gen_field: the address of card_constants.BLOCK
    lw   a0, 0(t0)          # gen_field: load card_constants.BLOCK
    bge s4, a0, endfor_394  # gen_branch_false: jump when < is false
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    add  a0, t0, s4         # gen_quick_item: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s5, a0             # gen_declare: mark lives in this register
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 84(sp)         # gen_address: keep where item 0 is
    la   t0, fat32_constants.ATTRIBUTES_AT# gen_field: the address of fat32_constants.ATTRIBUTES_AT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ATTRIBUTES_AT
    add  a0, s4, a0         # gen_binary: left + right
    lw   t0, 84(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lbu  a0, 0(a0)          # gen_index: load the item
    mv   s6, a0             # gen_declare: attributes lives in this register
    la   t0, fat32_constants.END_OF_FOLDER# gen_field: the address of fat32_constants.END_OF_FOLDER
    lw   a0, 0(t0)          # gen_field: load fat32_constants.END_OF_FOLDER
    bne s5, a0, next_397    # gen_branch_false: jump when == is false
    li   a0, 1              # gen_value: true
    j    fat32.folder_is_empty_end# gen_return: go to the end of the function
    j    endif_396          # gen_if: done so skip the other branches
next_397:
endif_396:
    la   t0, fat32_constants.DELETED# gen_field: the address of fat32_constants.DELETED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DELETED
    sub  a0, s5, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
    bnez a0, skip_399       # gen_binary: left is true so the right side of or is skipped
    la   t0, fat32_constants.DOT_CHAR# gen_field: the address of fat32_constants.DOT_CHAR
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DOT_CHAR
    sub  a0, s5, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_399:
    bnez a0, skip_398       # gen_binary: left is true so the right side of or is skipped
    la   t0, fat32_constants.LONG_NAME# gen_field: the address of fat32_constants.LONG_NAME
    lw   a0, 0(t0)          # gen_field: load fat32_constants.LONG_NAME
    sub  a0, s6, a0         # gen_binary: left - right
    seqz a0, a0             # gen_binary: 1 if that was 0 so left == right
skip_398:
    sb   a0, 92(sp)         # gen_declare: store it in skip
    lb   a0, 92(sp)         # gen_value: load skip
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: false
    bne t0, a0, next_401    # gen_branch_false: jump when == is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_is_empty_end# gen_return: go to the end of the function
    j    endif_400          # gen_if: done so skip the other branches
next_401:
endif_400:
step_395:
    la   t0, fat32_constants.ENTRY_BYTES# gen_field: the address of fat32_constants.ENTRY_BYTES
    lw   a0, 0(t0)          # gen_field: load fat32_constants.ENTRY_BYTES
    add  s4, s4, a0         # gen_binary: left + right
    j    for_393            # gen_for: go check again
endfor_394:
step_390:
    addi s3, s3, 1          # gen_register_addi: add straight from the register
    j    for_388            # gen_for: go check again
endfor_389:
    mv   a0, s1             # gen_value: which from its register
    sw   a0, 96(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_value: load cluster
    sw   a0, 100(sp)        # gen_call: keep input 2
    addi a0, sp, 32         # gen_unary: the address of cluster
    sw   a0, 104(sp)        # gen_call: keep input 3
    lw   a0, 96(sp)         # gen_call: input 1 into a0
    lw   a1, 100(sp)        # gen_call: input 2 into a1
    lw   a2, 104(sp)        # gen_call: input 3 into a2
    call fat32.next_cluster # gen_call: the answer comes back in a0
    sw   a0, 108(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 108(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_403    # gen_branch_false: jump when != is false
    li   a0, 0              # gen_value: false
    j    fat32.folder_is_empty_end# gen_return: go to the end of the function
    j    endif_402          # gen_if: done so skip the other branches
next_403:
endif_402:
    j    while_386          # gen_while: go check again
endwhile_387:
    li   a0, 1              # gen_value: true
    j    fat32.folder_is_empty_end# gen_return: go to the end of the function
fat32.folder_is_empty_end:
    lw   s1, 0(sp)          # gen_function: give the caller s1 back
    lw   s2, 4(sp)          # gen_function: give the caller s2 back
    lw   s3, 8(sp)          # gen_function: give the caller s3 back
    lw   s4, 12(sp)         # gen_function: give the caller s4 back
    lw   s5, 16(sp)         # gen_function: give the caller s5 back
    lw   s6, 20(sp)         # gen_function: give the caller s6 back
    lw   s7, 24(sp)         # gen_function: give the caller s7 back
    lw   ra, 316(sp)        # gen_function: load the return address back
    addi sp, sp, 320        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.delete
fat32.delete:
    addi sp, sp, -416       # gen_function: take the stack chunk
    sw   ra, 412(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    sw   a2, 8(sp)          # gen_function: store the low half of the input path
    sw   a3, 12(sp)         # gen_function: store the high half of the input path
    li   a0, 0              # gen_value: the number 0
    sw   a0, 16(sp)         # gen_declare: store it in folder
    li   a0, 0              # gen_value: the number 0
    sw   a0, 20(sp)         # gen_declare: store it in name_start
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 24(sp)         # gen_call: keep input 1
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 28(sp)         # gen_call: keep the low half of input 2
    sw   a1, 32(sp)         # gen_call: keep the high half of input 2
    addi a0, sp, 16         # gen_unary: the address of folder
    sw   a0, 36(sp)         # gen_call: keep input 3
    addi a0, sp, 20         # gen_unary: the address of name_start
    sw   a0, 40(sp)         # gen_call: keep input 4
    lw   a0, 24(sp)         # gen_call: input 1 into a0
    lw   a2, 28(sp)         # gen_call: the low half of input 2 into a2
    lw   a3, 32(sp)         # gen_call: the high half of input 2 into a3
    lw   a4, 36(sp)         # gen_call: input 3 into a4
    lw   a5, 40(sp)         # gen_call: input 4 into a5
    call fat32.parent_folder# gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_declare: store it in result
    lw   a0, 44(sp)         # gen_value: load result
    sw   a0, 48(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 48(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_405    # gen_branch_false: jump when != is false
    lw   a0, 44(sp)         # gen_value: load result
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_404          # gen_if: done so skip the other branches
next_405:
endif_404:
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    sw   a0, 52(sp)         # gen_call: keep the low half of input 1
    sw   a1, 56(sp)         # gen_call: keep the high half of input 1
    lw   a0, 20(sp)         # gen_value: load name_start
    sw   a0, 60(sp)         # gen_call: keep input 2
    lw   a0, 8(sp)          # gen_wide_value: load the low half of path
    lw   a1, 12(sp)         # gen_wide_value: load the high half of path
    mv   a0, a1             # gen_len: the length half
    sw   a0, 64(sp)         # gen_call: keep input 3
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 68(sp)         # gen_call: keep input 4
    lw   a0, 52(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 56(sp)         # gen_call: the high half of input 1 into a1
    lw   a2, 60(sp)         # gen_call: input 2 into a2
    lw   a3, 64(sp)         # gen_call: input 3 into a3
    lw   a4, 68(sp)         # gen_call: input 4 into a4
    call fat32.card_name    # gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_assign: store it in result
    lw   a0, 44(sp)         # gen_value: load result
    sw   a0, 72(sp)         # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 72(sp)         # gen_binary: get the left side of != back
    beq t0, a0, next_407    # gen_branch_false: jump when != is false
    lw   a0, 44(sp)         # gen_value: load result
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_406          # gen_if: done so skip the other branches
next_407:
endif_406:
    addi t0, sp, 76         # gen_zero_bytes: where found starts
    li   t1, 20             # gen_zero_bytes: how many bytes it is
    add  t1, t0, t1         # gen_zero_bytes: where it ends
zero_408:
    sb   zero, 0(t0)        # gen_zero_bytes: one byte to 0
    addi t0, t0, 1          # gen_zero_bytes: the next byte
    bltu t0, t1, zero_408   # gen_zero_bytes: again until the end
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 96(sp)         # gen_call: keep input 1
    lw   a0, 16(sp)         # gen_value: load folder
    sw   a0, 100(sp)        # gen_call: keep input 2
    la   t0, fat32.wanted   # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 104(sp)        # gen_call: keep input 3
    addi a0, sp, 76         # gen_unary: the address of found
    sw   a0, 108(sp)        # gen_call: keep input 4
    lw   a0, 96(sp)         # gen_call: input 1 into a0
    lw   a1, 100(sp)        # gen_call: input 2 into a1
    lw   a2, 104(sp)        # gen_call: input 3 into a2
    lw   a3, 108(sp)        # gen_call: input 4 into a3
    call fat32.find         # gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_assign: store it in result
    lw   a0, 44(sp)         # gen_value: load result
    sw   a0, 112(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 112(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_410    # gen_branch_false: jump when != is false
    lw   a0, 44(sp)         # gen_value: load result
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_409          # gen_if: done so skip the other branches
next_410:
endif_409:
    lw   a0, 84(sp)         # gen_field: load the field attributes
    sw   a0, 116(sp)        # gen_binary: keep the left side of AND
    la   t0, fat32_constants.FOLDER_BIT# gen_field: the address of fat32_constants.FOLDER_BIT
    lw   a0, 0(t0)          # gen_field: load fat32_constants.FOLDER_BIT
    lw   t0, 116(sp)        # gen_binary: get the left side of AND back
    and  a0, t0, a0         # gen_binary: keep the bits that are 1 in both
    mv   t0, a0             # gen_binary: keep the left side of != in t0
    li   a0, 0              # gen_value: the number 0
    beq t0, a0, next_412    # gen_branch_false: jump when != is false
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 120(sp)        # gen_call: keep input 1
    lw   a0, 76(sp)         # gen_field: load the field first
    sw   a0, 124(sp)        # gen_call: keep input 2
    lw   a0, 120(sp)        # gen_call: input 1 into a0
    lw   a1, 124(sp)        # gen_call: input 2 into a1
    call fat32.folder_is_empty# gen_call: the answer comes back in a0
    mv   t0, a0             # gen_binary: keep the left side of == in t0
    li   a0, 0              # gen_value: false
    bne t0, a0, next_414    # gen_branch_false: jump when == is false
    la   t0, fat32_constants.NOT_EMPTY# gen_field: the address of fat32_constants.NOT_EMPTY
    lw   a0, 0(t0)          # gen_field: load fat32_constants.NOT_EMPTY
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_413          # gen_if: done so skip the other branches
next_414:
endif_413:
    j    endif_411          # gen_if: done so skip the other branches
next_412:
endif_411:
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 128(sp)        # gen_call: keep input 1
    lw   a0, 128(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 132(sp)        # gen_call: keep input 1
    lw   a0, 88(sp)         # gen_field: load the field block
    sw   a0, 136(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 140(sp)        # gen_call: keep input 3
    lw   a0, 132(sp)        # gen_call: input 1 into a0
    lw   a1, 136(sp)        # gen_call: input 2 into a1
    lw   a2, 140(sp)        # gen_call: input 3 into a2
    call card.read_block    # gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_assign: store it in result
    lw   a0, 44(sp)         # gen_value: load result
    sw   a0, 144(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 144(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_416    # gen_branch_false: jump when != is false
    lw   a0, 44(sp)         # gen_value: load result
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_415          # gen_if: done so skip the other branches
next_416:
endif_415:
    la   a0, fat32.work     # gen_address: the address of work
    sw   a0, 148(sp)        # gen_address: keep where item 0 is
    lw   a0, 92(sp)         # gen_field: load the field at
    lw   t0, 148(sp)        # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    sw   a0, 152(sp)        # gen_assign_index: keep the address
    la   t0, fat32_constants.DELETED# gen_field: the address of fat32_constants.DELETED
    lw   a0, 0(t0)          # gen_field: load fat32_constants.DELETED
    andi a0, a0, 255        # gen_cast: keep the bottom 8 bits and zero the rest
    lw   t0, 152(sp)        # gen_assign_index: the address back into t0
    sb   a0, 0(t0)          # gen_assign_index: store it in the item
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 156(sp)        # gen_call: keep input 1
    lw   a0, 156(sp)        # gen_call: input 1 into a0
    call fat32.base_of      # gen_call: the answer comes back in a0
    sw   a0, 160(sp)        # gen_call: keep input 1
    lw   a0, 88(sp)         # gen_field: load the field block
    sw   a0, 164(sp)        # gen_call: keep input 2
    la   t0, fat32.work     # gen_quick_item: where item 0 is
    li   a0, 0              # gen_quick_item: how far in the item is
    add  a0, t0, a0         # gen_quick_item: the address of the item
    sw   a0, 168(sp)        # gen_call: keep input 3
    lw   a0, 160(sp)        # gen_call: input 1 into a0
    lw   a1, 164(sp)        # gen_call: input 2 into a1
    lw   a2, 168(sp)        # gen_call: input 3 into a2
    call card.write_block   # gen_call: the answer comes back in a0
    sw   a0, 44(sp)         # gen_assign: store it in result
    lw   a0, 44(sp)         # gen_value: load result
    sw   a0, 172(sp)        # gen_binary: keep the left side of !=
    la   t0, card_constants.OK# gen_field: the address of card_constants.OK
    lw   a0, 0(t0)          # gen_field: load card_constants.OK
    lw   t0, 172(sp)        # gen_binary: get the left side of != back
    beq t0, a0, next_418    # gen_branch_false: jump when != is false
    lw   a0, 44(sp)         # gen_value: load result
    j    fat32.delete_end   # gen_return: go to the end of the function
    j    endif_417          # gen_if: done so skip the other branches
next_418:
endif_417:
    lw   a0, 0(sp)          # gen_value: load which
    sw   a0, 176(sp)        # gen_call: keep input 1
    lw   a0, 76(sp)         # gen_field: load the field first
    sw   a0, 180(sp)        # gen_call: keep input 2
    lw   a0, 176(sp)        # gen_call: input 1 into a0
    lw   a1, 180(sp)        # gen_call: input 2 into a1
    call fat32.free_chain   # gen_call: the answer comes back in a0
    j    fat32.delete_end   # gen_return: go to the end of the function
fat32.delete_end:
    lw   ra, 412(sp)        # gen_function: load the return address back
    addi sp, sp, 416        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.globl fat32.print_layout
fat32.print_layout:
    addi sp, sp, -160       # gen_function: take the stack chunk
    sw   ra, 156(sp)        # gen_function: save the return address
    sw   a0, 0(sp)          # gen_function: store the input which
    la   a0, str_419        # gen_wide_value: the address of the string
    li   a1, 17             # gen_wide_value: how many letters it has
    sw   a0, 4(sp)          # gen_call: keep the low half of input 1
    sw   a1, 8(sp)          # gen_call: keep the high half of input 1
    lw   a0, 4(sp)          # gen_call: the low half of input 1 into a0
    lw   a1, 8(sp)          # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, fat32.partition_start_per_card# gen_address: the address of partition_start_per_card
    sw   a0, 12(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 12(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 16(sp)         # gen_call: keep input 1
    lw   a0, 16(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    la   a0, str_420        # gen_wide_value: the address of the string
    li   a1, 21             # gen_wide_value: how many letters it has
    sw   a0, 20(sp)         # gen_call: keep the low half of input 1
    sw   a1, 24(sp)         # gen_call: keep the high half of input 1
    lw   a0, 20(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 24(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, fat32.blocks_per_cluster_per_card# gen_address: the address of blocks_per_cluster_per_card
    sw   a0, 28(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 28(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 32(sp)         # gen_call: keep input 1
    lw   a0, 32(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    la   a0, str_421        # gen_wide_value: the address of the string
    li   a1, 6              # gen_wide_value: how many letters it has
    sw   a0, 36(sp)         # gen_call: keep the low half of input 1
    sw   a1, 40(sp)         # gen_call: keep the high half of input 1
    lw   a0, 36(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 40(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, fat32.fat_start_per_card# gen_address: the address of fat_start_per_card
    sw   a0, 44(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 44(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 48(sp)         # gen_call: keep input 1
    lw   a0, 48(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    la   a0, str_422        # gen_wide_value: the address of the string
    li   a1, 7              # gen_wide_value: how many letters it has
    sw   a0, 52(sp)         # gen_call: keep the low half of input 1
    sw   a1, 56(sp)         # gen_call: keep the high half of input 1
    lw   a0, 52(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 56(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, fat32.data_start_per_card# gen_address: the address of data_start_per_card
    sw   a0, 60(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 60(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 64(sp)         # gen_call: keep input 1
    lw   a0, 64(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    la   a0, str_423        # gen_wide_value: the address of the string
    li   a1, 15             # gen_wide_value: how many letters it has
    sw   a0, 68(sp)         # gen_call: keep the low half of input 1
    sw   a1, 72(sp)         # gen_call: keep the high half of input 1
    lw   a0, 68(sp)         # gen_call: the low half of input 1 into a0
    lw   a1, 72(sp)         # gen_call: the high half of input 1 into a1
    call print.print        # gen_call: the answer comes back in a0
    la   a0, fat32.root_cluster_per_card# gen_address: the address of root_cluster_per_card
    sw   a0, 76(sp)         # gen_address: keep where item 0 is
    lw   a0, 0(sp)          # gen_value: load which
    slli a0, a0, 2          # gen_address: the item number times the size
    lw   t0, 76(sp)         # gen_address: where item 0 is back into t0
    add  a0, a0, t0         # gen_address: the address of the item
    lw   a0, 0(a0)          # gen_index: load the item
    sw   a0, 80(sp)         # gen_call: keep input 1
    lw   a0, 80(sp)         # gen_call: input 1 into a0
    call print.num          # gen_call: the answer comes back in a0
    call print.nl           # gen_call: the answer comes back in a0
fat32.print_layout_end:
    lw   ra, 156(sp)        # gen_function: load the return address back
    addi sp, sp, 160        # gen_function: give the stack chunk back
    ret                     # gen_function: go back to the caller

.section .rodata
str_1:
    .ascii "boot: "
str_2:
    .ascii ", error "
str_5:
    .ascii "boot: starting\n"
str_8:
    .ascii "no card"
str_11:
    .ascii "card not FAT32"
str_12:
    .ascii "KERNEL.BIN"
str_15:
    .ascii "cant find KERNEL.BIN"
str_16:
    .ascii "boot: kernel is "
str_17:
    .ascii " bytes, starting it\n"
str_419:
    .ascii "fat32: partition "
str_420:
    .ascii ", blocks per cluster "
str_421:
    .ascii ", fat "
str_422:
    .ascii ", data "
str_423:
    .ascii ", root cluster "
# link: libraries/asm/print.s
# link: libraries/asm/cpu.s
