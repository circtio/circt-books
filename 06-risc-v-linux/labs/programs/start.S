# The first instructions of every program
        .section .first, "ax"
        .globl _start
_start: la    sp, stack_top
        call  main
        li    t0, 0x100000
        sw    zero, 0(t0)
stay:   j     stay
