# clock.s for the board, qemu's is in runtime/qemu

.equ MTIME, 0xE6000000
.equ MTIMECMP, 0xE6000008
.equ HIGH, 4
.equ NEVER, 0xFFFFFFFF
.equ PER_MS, 50000

    .text

.globl clock.timer_now
.globl clock.set_alarm
.globl clock.ticks_per_ms

# clock.ticks_per_ms: how many counts in a ms
# gives back a0
clock.ticks_per_ms:
    li   a0, PER_MS
    ret

# clock.timer_now: the timer count right now
# gives back a0 = low half, a1 = high half
# reads high low high, again if the highs differ
clock.timer_now:
    li   t0, MTIME
1:  lw   a1, HIGH(t0)
    lw   a0, 0(t0)
    lw   t1, HIGH(t0)
    bne  a1, t1, 1b
    ret

# clock.set_alarm: ring when the count reaches when
# a0 = low half, a1 = high half
# high goes to never first so a half written alarm cant ring
clock.set_alarm:
    li   t0, MTIMECMP
    li   t1, NEVER
    sw   t1, HIGH(t0)
    sw   a0, 0(t0)
    sw   a1, HIGH(t0)
    ret
