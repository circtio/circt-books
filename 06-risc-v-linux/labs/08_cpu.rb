require_relative '05_registers'
require_relative '05_alu'
require_relative '08_decoder'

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
  # Where the numbers are
  output :d_addr, width: 32
  output :d_store
  output :d_mask, width: 4
  output :d_out, width: 32
  input :d_word, width: 32
  # For looking on: what has just been done?
  output :done
  output :done_pc, width: 32
  output :done_rd, width: 5
  output :done_value, width: 32

  wires pc: 32, inst: 32
  wires next_pc: 32

  # What the instruction wants
  wires writes: 1, from_pc: 1, from_zero: 1, use_imm: 1, imm: 32, which: 3, other: 1
  wires load: 1, store: 1
  wires branch: 1, jal: 1, jalr: 1
  connect :decoder, Decoder,
          inst: :inst, writes: :writes, from_pc: :from_pc, from_zero: :from_zero,
          load: :load, store: :store,
          branch: :branch, jal: :jal, jalr: :jalr,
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

    # ---- The memory
    f3 = inst[14..12]
    lane = result[1..0]
    d_addr <= result
    d_store <= store & done
    d_mask <= case_select(f3[1..0], {
      0 => lit(1, width: 4) << lane,
      1 => mux(lane[1], lit(0b1100, width: 4), lit(0b0011, width: 4))
    }, default: lit(0b1111, width: 4))
    d_out <= case_select(f3[1..0], {
      0 => b[7..0].replicate(4), 1 => b[15..0].replicate(2)
    }, default: b)
    byte = case_select(lane, {
      0 => d_word[7..0], 1 => d_word[15..8], 2 => d_word[23..16]
    }, default: d_word[31..24])
    half = mux(lane[1], d_word[31..16], d_word[15..0])
    loaded = case_select(f3, {
      0 => cat(byte[7].replicate(24), byte), 1 => cat(half[15].replicate(16), half),
      4 => cat(lit(0, width: 24), byte), 5 => cat(lit(0, width: 16), half)
    }, default: d_word)

    # ---- Where next?
    after = pc + 4
    truth = case_select(f3[2..1], {0 => equal, 2 => less}, default: below)
    goes = jal | (branch & (truth ^ f3[0]))
    next_pc <= mux(jalr, cat(result[31..1], lit(0, width: 1)), mux(goes, pc + imm, after))
    value <= mux(load, loaded, mux(jal | jalr, after, result))

    done_pc <= pc
    done_rd <= mux(writes, rd, lit(0, width: 5))
    done_value <= value
  end

  # In the first tick after the reset, the PC is still 0 and nothing is done.
  sequential clock: :clk, reset: :rst, reset_values: {pc: 0, done: 0} do
    done <= lit(1, width: 1)
    pc <= mux(done, next_pc, start)
  end
end
