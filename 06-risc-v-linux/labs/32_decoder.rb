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
  output :branch
  output :jal
  output :jalr
  output :reads_a              # does it want the first register?
  output :reads_b
  output :late                 # the result isn't there until after M
  output :maths                # multiply and divide
  output :fence
  output :system
  output :legal
  output :atomic

  behavior do
    op = inst[6..2]
    f3 = inst[14..12]
    f7 = inst[31..25]
    is = ->(code) { op == code }
    sums = is.(0b01100)
    small_sums = is.(0b00100)
    lui = is.(0b01101)
    auipc = is.(0b00101)
    loads = is.(0b00000)
    stores = is.(0b01000)
    branches = is.(0b11000)
    calls = is.(0b11011)
    far_calls = is.(0b11001)
    systems = is.(0b11100)
    fences = is.(0b00011)
    atomics = is.(0b01011)

    # The number in the instruction, with its sign
    sign = inst[31]
    i = cat(sign.replicate(21), inst[30..20])
    u = cat(inst[31..12], lit(0, width: 12))
    s = cat(sign.replicate(21), inst[30..25], inst[11..7])
    b = cat(sign.replicate(20), inst[7], inst[30..25], inst[11..8], lit(0, width: 1))
    j = cat(sign.replicate(12), inst[19..12], inst[20], inst[30..21], lit(0, width: 1))
    imm <= case_select(op, {
      0b01011 => lit(0, width: 32),
      0b01101 => u, 0b00101 => u, 0b01000 => s, 0b11000 => b, 0b11011 => j
    }, default: i)

    writes <= ~stores & ~branches & ~fences & ~(systems & (f3 == 0))
    from_pc <= auipc
    from_zero <= lui
    use_imm <= ~sums & ~branches
    # Everything that isn't a sum adds: a register and a distance.
    which <= mux(sums | small_sums, f3, lit(0, width: 3))
    other <= inst[30] & (sums | (small_sums & (f3 == 5)))
    load <= loads
    store <= stores
    branch <= branches
    jal <= calls
    jalr <= far_calls
    reads_a <= ~(lui | auipc | calls | (systems & f3[2]))
    reads_b <= sums | stores | branches | atomics
    late <= loads | atomics | systems | (sums & (f7 == 1))
    maths <= sums & (f7 == 1)
    system <= systems
    fence <= fences
    atomic <= atomics

    # Which numbers aren't an instruction at all?
    yes = lit(1, width: 1)
    no = lit(0, width: 1)
    good_shift = (f7 == 0) | ((f7 == 0x20) & (f3 == 5))
    good_sum = (f7 == 0) | (f7 == 1) | ((f7 == 0x20) & ((f3 == 0) | (f3 == 5)))
    # ecall, ebreak, mret, sret, wfi, and sfence.vma with any two registers
    alone = case_select(inst[31..7], {
      0x0000000 => yes, 0x0002000 => yes, 0x0604000 => yes, 0x0204000 => yes, 0x020a000 => yes
    }, default: (f7 == 9) & (inst[11..7] == 0))
    good_atomic = (f3 == 2) & case_select(inst[31..27], {
      0 => yes, 1 => yes, 2 => inst[24..20] == 0, 3 => yes, 4 => yes, 8 => yes, 12 => yes,
      16 => yes, 20 => yes, 24 => yes, 28 => yes
    }, default: no)
    legal <= (inst[1..0] == 3) & case_select(op, {
      0b01101 => yes, 0b00101 => yes, 0b11011 => yes,
      0b01100 => good_sum,
      0b00100 => (f3[1..0] != 1) | good_shift,
      0b00000 => (f3 != 3) & (f3 != 6) & (f3 != 7),
      0b01000 => f3 < 3,
      0b11000 => (f3 != 2) & (f3 != 3),
      0b11001 => f3 == 0,
      0b01011 => good_atomic,
      0b00011 => f3 < 2,
      0b11100 => mux(f3 == 0, alone, f3 != 4)
    }, default: no)
  end
end
