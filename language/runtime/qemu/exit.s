# exit.s: stops QEMU. Only for running in QEMU, the real console has no such thing.
# It only uses a0 and t0-t1, and never touches ra.

    .text

# let the other files see this label
.globl exit

# exit: stop QEMU with exit code a0 (0 = pass, anything else = fail)
exit:
    li   t0, 0x100000         # QEMU test device
    beqz a0, 1f
    slli a0, a0, 16           # fail: write (code << 16) | 0x3333
    li   t1, 0x3333
    or   t1, a0, t1
    sw   t1, 0(t0)
    j    2f
1:  li   t1, 0x5555           # pass: write 0x5555
    sw   t1, 0(t0)
2:  j    2b                   # wait for QEMU to stop
