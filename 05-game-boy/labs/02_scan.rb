require 'circt'

# Where are we? 456 ticks to a line, and 154 lines to a picture
class Scan < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :on
  output :tick, width: 9
  output :line, width: 8
  output :last

  behavior do
    last <= (tick == 455)
  end

  sequential clock: :clk, reset: :rst, reset_values: {tick: 0, line: 0} do
    tick <= mux(~on | last, lit(0, width: 9), tick + 1)
    line <= mux(~on, lit(0, width: 8),
            mux(last, mux(line == 153, lit(0, width: 8), line + 1), line))
  end
end
