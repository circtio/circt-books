require_relative '25_random'

# M prepares everything and hands over to a program in some mode. S gets
# some of the calls, and M the others.
class Modes < Trouble
  HANDLER = <<~END
            j     BEGIN
    CALLED: csrw  mscratch, t0
            li    t0, 0x20000
            csrc  mstatus, t0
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
            csrwi mip, 2
            la    t0, ROOM
            lw    t1, 0(t0)
            csrr  t0, mscratch
            mret
    ROOM:   .word 0
            .align 4
    LOWER:  csrw  sscratch, t0
            csrr  t0, scause
            blt   t0, zero, BELL
            csrr  t0, sepc
            addi  t0, t0, 4
            csrw  sepc, t0
            csrr  t0, sscratch
            sret
    BELL:   csrci sip, 2
            csrr  t0, sscratch
            sret
    BEGIN:  la    t0, CALLED
            csrw  mtvec, t0
            la    t0, LOWER
            csrw  stvec, t0
            li    t0, 0x02004000
            sw    zero, 4(t0)
            sw    zero, 0(t0)
            li    t0, 0x82
            csrw  mie, t0
            li    t0, 0x222
            csrw  mideleg, t0
            li    t0, LIST
            csrw  medeleg, t0
            li    t0, OPEN
            csrw  mcounteren, t0
            csrw  scounteren, t0
            li    t0, STATUS
            csrw  mstatus, t0
            la    t0, BODY
            csrw  mepc, t0
            mret
    BODY:
  END
  SAFE = %w[mcause mtval mepc mstatus mip scause stval sepc sstatus sip instret cycle time]
  WRONG = Trouble::WRONG + %i[wfi mret sret csr csr csr]

  def initialize(random, mode:, **rest)
    @mode = mode
    super(random, **rest)
  end

  def prepare(text)
    super(text.sub('LIST', @random.rand(0x10000).to_s).sub('OPEN', @random.rand(8).to_s)
              .sub('STATUS', ((@random.rand(0x100000) & 0xc00a2) | (@mode << 11)).to_s))
  end

  # In a mode that's allowed to, mret would jump to wherever mepc points.
  def wrong(kind)
    return if kind == :mret && @mode == 3 || kind == :sret && @mode > 0

    super
  end
end
