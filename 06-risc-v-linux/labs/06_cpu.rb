require_relative '05_registers'
require_relative '05_alu'
require_relative '06_decoder'

# A processor that needs one tick for every instruction
class Cpu < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :start, width: 32
  # Where the instructions are
  output :i_addr, width: 32
  input :i_word, width: 32
  # For looking on: what has just been done?
  output :done
  output :done_pc, width: 32
  output :done_rd, width: 5
  output :done_value, width: 32

  wires pc: 32, inst: 32

  # What the instruction wants
  wires writes: 1, from_pc: 1, from_zero: 1, use_imm: 1, imm: 32, which: 3, other: 1
  connect :decoder, Decoder,
          inst: :inst, writes: :writes, from_pc: :from_pc, from_zero: :from_zero,
          use_imm: :use_imm, imm: :imm, which: :which, other: :other

  wires rd: 5, rs1: 5, rs2: 5, a: 32, b: 32, value: 32, saves: 1
  connect :registers, Registers, clk: :clk, writes: :saves, rd: :rd, value: :value,
                                 rs1: :rs1, rs2: :rs2, a: :a, b: :b

  wires left: 32, right: 32, result: 32, equal: 1, less: 1, below: 1
  connect :alu, Alu, a: :left, b: :right, which: :which, other: :other,
                     result: :result, equal: :equal, less: :less, below: :below

  behavior do
    i_addr <= pc
    inst <= i_word
    rd <= inst[11..7]
    rs1 <= inst[19..15]
    rs2 <= inst[24..20]
    left <= mux(from_pc, pc, mux(from_zero, lit(0, width: 32), a))
    right <= mux(use_imm, imm, b)
    saves <= writes & done
    value <= result

    done_pc <= pc
    done_rd <= mux(writes, rd, lit(0, width: 5))
    done_value <= value
  end

  # In the first tick after the reset, the PC is still 0 and nothing is done.
  sequential clock: :clk, reset: :rst, reset_values: {pc: 0, done: 0} do
    done <= lit(1, width: 1)
    pc <= mux(done, pc + 4, start)
  end
end
