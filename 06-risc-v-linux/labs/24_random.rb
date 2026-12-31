require_relative '09_random'

# Programs that make no sense and go wrong, too. Whatever happens, the
# handler goes on with the next instruction.
class Trouble < Nonsense
  HANDLER = <<~END
            j     BEGIN
    CALLED: csrw  mscratch, t0
            csrr  t0, mepc
            addi  t0, t0, 4
            csrw  mepc, t0
            csrr  t0, mscratch
            mret
    BEGIN:  la    t0, CALLED
            csrw  mtvec, t0
  END
  # What a program may do to the control registers without losing its way
  SAFE = %w[mcause mtval mepc mstatus]
  WRONG = %i[ecall ebreak unknown crooked nowhere csr]

  def initialize(random, trouble: 6, spread: 24, **rest)
    super(random, spread: spread, base: 0x8000_0000, **rest)
    @trouble = trouble
    prepare(self.class::HANDLER)
  end

  def prepare(text)
    handler, = assemble(text, at: 0x8000_0000)
    @words = handler.each_slice(4).map { |four| four.each_with_index.sum { |b, i| b << (8 * i) } }
  end

  def one(name)
    super
    wrong(pick(self.class::WRONG)) if @random.rand(@trouble) == 0
  end

  def wrong(kind)
    case kind
    when :unknown then @words << pick([0, 0xffff_ffff, 0x0000_707b])
    when :crooked then add(pick(%w[lw sw lh sh]), register, 31, 2 * @random.rand(8) + 1)
    when :nowhere then add(pick(%w[lw sb]), register, 0, -4)
    when :csr
      add(pick(%w[csrrw csrrs csrrc csrrwi csrrsi csrrci]), register,
          REGISTERS[pick(self.class::SAFE)], register)
    else add(kind.to_s)
    end
  end
end
