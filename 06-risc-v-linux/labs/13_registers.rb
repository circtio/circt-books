require_relative '05_ram'
require_relative '05_connect'
ram :RegisterCells, 32, 32, readers: 2

# 32 registers of 32 bits. In one tick, two can be read and one written.
class Registers < CIRCT::Component
  include CIRCT::DSL::Behavior
  extend Connect
  input :clk
  input :writes
  input :rd, width: 5
  input :value, width: 32
  input :rs1, width: 5
  input :rs2, width: 5
  output :a, width: 32
  output :b, width: 32
  wires really: 1, cell_a: 32, cell_b: 32

  connect :cells, RegisterCells, clk: :clk, we: :really, to: :rd, din: :value,
                                 from: :rs1, dout: :cell_a, from2: :rs2, dout2: :cell_b
  behavior do
    # Nothing is ever written into register 0, so it stays 0.
    really <= writes & (rd != 0)
    # What's being written in this tick can already be read.
    a <= mux(really & (rd == rs1), value, cell_a)
    b <= mux(really & (rd == rs2), value, cell_b)
  end
end
