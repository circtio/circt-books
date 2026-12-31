# The same as in switch.S, but for the supervisor. sscratch has the address of a box with room for
# 32 words. All the registers of the program go there: x1 to x31 each in
# its own place, and the pc where x0 would be.
        .globl called
        .align 2
called: csrrw a0, sscratch, a0      # now a0 is the box
        .irp  n, 1,2,3,4,5,6,7,8,9
        sw    x\n, 4*\n(a0)
        .endr
        .irp  n, 11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
        sw    x\n, 4*\n(a0)
        .endr
        csrr  t0, sscratch
        sw    t0, 4*10(a0)
        csrr  t0, sepc
        sw    t0, 0(a0)
        la    sp, stack_top         # the kernel has a stack of its own
        call  choose                # give it the box, and get one back

# a0 is the box of the program that goes on.
        .globl go_on
go_on:  csrw  sscratch, a0
        lw    t0, 0(a0)
        csrw  sepc, t0
        .irp  n, 1,2,3,4,5,6,7,8,9
        lw    x\n, 4*\n(a0)
        .endr
        .irp  n, 11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31
        lw    x\n, 4*\n(a0)
        .endr
        lw    x10, 4*10(a0)
        sret
