# start.s for the board (run.sh, the default, and -kernel): the first code that runs. It is linked into every program.
# It is the only thing in the .text.start section, and link.ld puts that section first,
# so _start sits at 0x80000000, where the CPU begins after power-on.
# we get the CPU and memory ready for a Rivet program, then call main.
# The _names come from link.ld. make sure its the right one

# good god help me remember all ts
.equ CACHE_CONTROL, 0x7CA       # Andes' cache switch register (mcache_ctl), bit 0 = instruction cache on, bit 1 = data cache on
.equ FLOAT_ON, 0x2000           # mstatus bit 13: the float unit, off after reset
.equ UART2_BASE, 0xF0300000     # the serial port that goes to COM11 on the PC
.equ UART_LINE_CONTROL, 0x2C    # its line control register
.equ UART_DIVISOR_LOW, 0x20     # with the divisor latch bit on: the speed divisor (low byte)
.equ UART_DIVISOR_HIGH, 0x24    # with the divisor latch bit on: the speed divisor (high byte)
.equ UART_FIFO_CONTROL, 0x28    # its fifo control register
.equ DIVISOR_LATCH_ON, 0x80     # line control bit 7: 0x20 and 0x24 become the divisor
.equ EIGHT_BITS, 0x03           # line control: 8 data bits, no parity, 1 stop bit, divisor latch off
.equ BAUD_115200, 27            # the divisor that gives 115,200 baud (same as card_dump.s)
.equ FIFO_RESET_ON, 0x07        # fifo control: fifos on, both emptied

.section .text.start
.globl _start

_start:
    # 1. the instruction cache, the code runs from slow flash, the cache keeps recent code close
    # and the data cache, for loads and stores to ddr3
    li   t0, 3
    csrs CACHE_CONTROL, t0

    # 2. the float unit, or the first float instruction would stop the CPU
    li   t0, FLOAT_ON
    csrs mstatus, t0

    # 3. the serial port: 115,200 baud, 8 bits, so print works
    li   t0, UART2_BASE
    li   t1, DIVISOR_LATCH_ON
    sw   t1, UART_LINE_CONTROL(t0)      # next two writes set the speed
    li   t1, BAUD_115200
    sw   t1, UART_DIVISOR_LOW(t0)
    sw   zero, UART_DIVISOR_HIGH(t0)
    li   t1, EIGHT_BITS
    sw   t1, UART_LINE_CONTROL(t0)      # 8 bits, and back to normal registers
    li   t1, FIFO_RESET_ON
    sw   t1, UART_FIFO_CONTROL(t0)

    # 4. the stack, at the top of DLM, it grows down
    la   sp, _stack_top

    # 5. copy .data's starting values from flash into DLM, 4 bytes at a time
    la   t0, _data_stored               # read from here (flash)
    la   t1, _data_start                # write to here (DLM)
    la   t2, _data_end                  # stop here
copy_data:
    bgeu t1, t2, copy_done              # all copied? go on
    lw   t3, 0(t0)
    sw   t3, 0(t1)                      # sw? sonic wave?
    addi t0, t0, 4
    addi t1, t1, 4
    j    copy_data
copy_done:

    # 6. fill .bss with zeros
    la   t1, _bss_start
    la   t2, _bss_end
zero_bss:
    bgeu t1, t2, zero_done              # all zeroed? go on
    sw   zero, 0(t1)
    addi t1, t1, 4
    j    zero_bss
zero_done:

    # 7. run the program
    call main

    # 8. main returned, there is nothing to go back to on the board, so wait here
stop:
    j    stop
