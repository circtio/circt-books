require 'circt'

# Like the first one, but one column in each line takes two ticks more.
# That makes a line 912 ticks long, or 228 times four.
class Scan < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  output :tick, width: 4
  output :column, width: 7
  output :line, width: 9
  output :last
  output :visible
  output :sync

  sequential clock: :clk, reset: :rst,
             reset_values: {tick: 0, column: 0, line: 0} do
    end_of_line = last & (column == 64)
    tick <= mux(last, lit(0, width: 4), tick + 1)
    column <= mux(end_of_line, lit(0, width: 7),
                  mux(last, column + 1, column))
    line <= mux(end_of_line, mux(line == 261, lit(0, width: 9), line + 1),
                line)
  end

  behavior do
    last <= mux(column == 44, tick == 15, tick == 13)
    visible <= (column < 40) & (line < 192)
    to_left = (column >= 48) & (column < 53)
    to_top = (line >= 224) & (line < 228)
    sync <= to_left | to_top
  end
end
