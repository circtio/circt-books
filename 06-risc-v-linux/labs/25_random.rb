require_relative '24_random'

# The same, with a timer that calls again and again
class Hurry < Trouble
  HANDLER = <<~END
            j     BEGIN
    CALLED: csrw  mscratch, t0
            csrr  t0, mcause
            blt   t0, zero, TIMER
            csrr  t0, mepc
            addi  t0, t0, 4
            csrw  mepc, t0
            csrr  t0, mscratch
            mret
    TIMER:  la    t0, ROOM
            sw    t1, 0(t0)
            li    t0, 0x02004000
            lw    t1, 0(t0)
            addi  t1, t1, 47
            sw    t1, 0(t0)
            la    t0, ROOM
            lw    t1, 0(t0)
            csrr  t0, mscratch
            mret
    ROOM:   .word 0
    BEGIN:  la    t0, CALLED
            csrw  mtvec, t0
            li    t0, 0x02004000
            sw    zero, 4(t0)
            sw    zero, 0(t0)
            li    t0, 0x80
            csrw  mie, t0
  END
  SAFE = %w[mcause mtval mepc mstatus mip]
  WRONG = Trouble::WRONG + %i[wfi]
end
