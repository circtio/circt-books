require_relative '05_connect'

# The control registers: what to do if something happens, and what has
# happened. The numbers are the same as in the model.
class Csr < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  # An instruction reads or changes one
  input :number, width: 12
  input :write
  input :other, width: 32
  input :how, width: 2           # 1: write, 2: set bits, 3: clear bits
  output :value, width: 32
  output :allowed
  # A program is called away, and goes back
  input :trap
  input :cause, width: 6         # the highest bit says it's an interrupt
  input :tval, width: 32
  input :pc, width: 32
  output :target, width: 32
  input :mret
  output :back, width: 32
  input :retired                 # an instruction has been finished

  KEEPS = {
    # The bits of mstatus
    mie: 1, mpie: 1,
    # Whole registers
    mtvec: 32, mscratch: 32, mepc: 32, mcause: 32, mtval: 32,
    cycles: 64, instructions: 64
  }
  wires KEEPS
  wires new_value: 32, mstatus: 32

  behavior do
    zeros = ->(width) { lit(0, width: width) }
    mstatus <= cat(zeros.(19), lit(3, width: 2), zeros.(3), mpie, zeros.(3), mie, zeros.(3))

    table = {
      0x300 => mstatus, 0x305 => mtvec, 0x340 => mscratch, 0x341 => mepc, 0x342 => mcause, 0x343 => mtval,
      0xb00 => cycles[31..0], 0xb02 => instructions[31..0],
      0xb80 => cycles[63..32], 0xb82 => instructions[63..32], 0xf14 => zeros.(32)
    }
    value <= case_select(number, table, default: zeros.(32))
    exists = case_select(number, table.transform_values { lit(1, width: 1) }, default: zeros.(1))
    allowed <= exists
    changing = value
    new_value <= case_select(how, {1 => other, 2 => changing | other}, default: changing & ~other)

    target <= mtvec
    back <= mepc
  end

  sequential clock: :clk, reset: :rst, reset_values: KEEPS.transform_values { 0 } do
    v = new_value
    at = ->(which) { write & (number == which) }
    no = lit(0, width: 1)
    yes = lit(1, width: 1)
    full_cause = cat(cause[5], lit(0, width: 26), cause[4..0])
    aligned = cat(v[31..2], lit(0, width: 2))

    # Being called: remember where and why, and allow no interrupts.
    mie <= mux(trap, no, mux(mret, mpie, mux(at.(0x300), v[3], mie)))
    mpie <= mux(trap, mie, mux(mret, yes, mux(at.(0x300), v[7], mpie)))
    mepc <= mux(trap, pc, mux(at.(0x341), aligned, mepc))
    mcause <= mux(trap, full_cause, mux(at.(0x342), v, mcause))
    mtval <= mux(trap, tval, mux(at.(0x343), v, mtval))

    mtvec <= mux(at.(0x305), aligned, mtvec)
    mscratch <= mux(at.(0x340), v, mscratch)
    cycles <= (cycles + 1)[63..0]
    instructions <= (instructions + retired)[63..0]
  end
end
