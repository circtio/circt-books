require 'circt'

# The glass of a Game Boy. Dots are pushed in from the side, and `latch`
# puts the whole row on the glass. `top` goes back to the first row. It
# keeps what it shows in a notebook, four dots to a byte.
class Panel < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :dot, width: 2
  input :shift
  input :latch
  input :top
  output :write
  output :place, width: 13
  output :byte, width: 8
  wire :row_start, width: 13
  wire :count, width: 8
  wire :three, width: 6

  behavior do
    write <= shift & (count[1..0] == 3) & (count < 160)
    place <= row_start + count[7..2]
    byte <= cat(three, dot)
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {row_start: 0, count: 0, three: 0} do
    three <= mux(shift, cat(three[3..0], dot), three)
    count <= mux(latch | top, lit(0, width: 8),
             mux(shift & (count != 255), count + 1, count))
    row_start <= mux(top, lit(0, width: 13),
                 mux(latch & (row_start < 5720), row_start + 40, row_start))
  end
end
