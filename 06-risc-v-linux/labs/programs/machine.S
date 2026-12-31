# The little that M still does. It starts the kernel in S, and it
# answers the timer: set the next alarm, and ring for the kernel.
        .section .first, "ax"
        .globl _start
_start: la    sp, stack_top
        li    t0, 0xb1ff
        csrw  medeleg, t0           # S gets everything that goes wrong,
        li    t0, 0x222
        csrw  mideleg, t0           # and its own interrupts.
        la    t0, alarm
        csrw  mtvec, t0
        la    t0, room
        csrw  mscratch, t0
        li    t0, 0x02004000
        sw    zero, 4(t0)
        li    t1, 2000
        sw    t1, 0(t0)
        li    t0, 0x80
        csrw  mie, t0
        li    t0, 7
        csrw  mcounteren, t0        # S may look at the clock.
        li    t0, 0x0800
        csrw  mstatus, t0           # We came from S, or so it seems,
        la    t0, main
        csrw  mepc, t0              # and that's where we go back to.
        mret

        .align 2
alarm:  csrrw t0, mscratch, t0
        sw    t1, 0(t0)
        sw    t2, 4(t0)
        li    t1, 0x02004000
        lw    t2, 0(t1)
        addi  t2, t2, 2000
        sw    t2, 0(t1)
        li    t1, 2
        csrs  mip, t1               # an interrupt for S
        lw    t1, 0(t0)
        lw    t2, 4(t0)
        csrrw t0, mscratch, t0
        mret

        .bss
        .align 2
room:   .space 8
