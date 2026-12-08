# timer.s for qemu, the board's is in runtime

.equ MTIME, 0x0200BFF8
.equ MTIMECMP, 0x02004000
.equ HIGH, 4
.equ NEVER, 0xFFFFFFFF
.equ PER_MS, 10000

    .text

.globl runtime.timer_now
.globl runtime.set_alarm
.globl runtime.ticks_per_ms

# runtime.ticks_per_ms: how many counts in a ms
# gives back a0
runtime.ticks_per_ms:
    li   a0, PER_MS
    ret

# runtime.timer_now: the timer count right now
# gives back a0 = low half, a1 = high half
# reads high low high, again if the highs differ
runtime.timer_now:
    li   t0, MTIME
1:  lw   a1, HIGH(t0)
    lw   a0, 0(t0)
    lw   t1, HIGH(t0)
    bne  a1, t1, 1b
    ret

# runtime.set_alarm: ring when the count reaches when
# a0 = low half, a1 = high half
# high goes to never first so a half written alarm cant ring
runtime.set_alarm:
    li   t0, MTIMECMP
    li   t1, NEVER
    sw   t1, HIGH(t0)
    sw   a0, 0(t0)
    sw   a1, HIGH(t0)
    ret
