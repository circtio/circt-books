require 'circt'

# What does the instruction want? Every output is one bit of the answer.
class Decoder < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :inst, width: 32
  output :writes               # a result for a register
  output :from_pc              # the ALU's left number is the PC
  output :from_zero            # ... or 0
  output :use_imm              # the right number comes from the instruction
  output :imm, width: 32
  output :which, width: 3      # what the ALU does
  output :other
  output :load
  output :store

  behavior do
    op = inst[6..2]
    f3 = inst[14..12]
    is = ->(code) { op == code }
    sums = is.(0b01100)
    small_sums = is.(0b00100)
    lui = is.(0b01101)
    auipc = is.(0b00101)
    loads = is.(0b00000)
    stores = is.(0b01000)

    # The number in the instruction, with its sign
    sign = inst[31]
    i = cat(sign.replicate(21), inst[30..20])
    u = cat(inst[31..12], lit(0, width: 12))
    s = cat(sign.replicate(21), inst[30..25], inst[11..7])
    imm <= mux(lui | auipc, u, mux(stores, s, i))

    writes <= ~stores
    from_pc <= auipc
    from_zero <= lui
    use_imm <= ~sums
    # Everything that isn't a sum adds: a register and a distance.
    which <= mux(sums | small_sums, f3, lit(0, width: 3))
    other <= inst[30] & (sums | (small_sums & (f3 == 5)))
    load <= loads
    store <= stores
  end
end
