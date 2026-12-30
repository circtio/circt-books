require 'circt'

# Eight buttons on six wires, at FF00
class Buttons < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  # From the top: down, up, left, right, start, select, B, A
  input :keys, width: 8
  output :pressed
  wire :rows, width: 2
  wire :columns, width: 4
  wire :before, width: 4

  behavior do
    arrows = keys[7..4] & (~rows[0]).replicate(4)
    others = keys[3..0] & (~rows[1]).replicate(4)
    columns <= ~(arrows | others)
    dout <= mux(addr == 0, cat(lit(3, width: 2), rows, columns),
                lit(0xff, width: 8))
    pressed <= ((before & ~columns) != 0)
  end

  sequential clock: :clk, reset: :rst, reset_values: {rows: 3, before: 15} do
    rows <= mux(we & (addr == 0), din[5..4], rows)
    before <= columns
  end
end
