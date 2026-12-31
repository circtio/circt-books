# The program that runs before Linux, and behind it
        .section .first, "ax"
        .globl _start
_start: la    sp, stack_top
        csrw  mscratch, sp
        la    t0, called
        csrw  mtvec, t0
        j     main

# mscratch holds our stack while somebody else is running.
        .text
        .align 2
called: csrrw sp, mscratch, sp
        addi  sp, sp, -128
        .irp  n, 1,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
        sw    x\n, 4*\n(sp)
        .endr
        csrr  t0, mscratch
        sw    t0, 4*2(sp)
        addi  t0, sp, 128
        csrw  mscratch, t0
        mv    a0, sp
        call  handle
        lw    t0, 4*2(sp)
        csrw  mscratch, t0
        .irp  n, 1,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
        lw    x\n, 4*\n(sp)
        .endr
        addi  sp, sp, 128
        csrrw sp, mscratch, sp
        mret
