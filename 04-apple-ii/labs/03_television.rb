require 'circt'

# As much of a television as we need. Two wires go in, the picture and
# the sync. It writes what it sees into a notebook, eight dots to a byte.
class Television < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :video
  input :sync
  output :write
  output :place, width: 15
  output :byte, width: 8
  output :color
  wire :before
  wire :length, width: 11
  wire :x, width: 10
  wire :row, width: 9
  wire :seven, width: 7
  wire :burst

  behavior do
    # The part that you see begins 181 ticks after the end of a sync.
    across = (x >= 181) & (x < 741)
    down = (row >= 34) & (row < 226)
    eighth = x[2..0] == 4
    write <= across & down & eighth
    byte <= cat(video, seven)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    before: 0, length: 0, x: 0, row: 0, seven: 0, place: 0, burst: 0,
    color: 0
  } do
    before <= sync
    ended = before & ~sync
    long = length[10]
    length <= mux(~sync, lit(0, width: 11), mux(long, length, length + 1))
    x <= mux(ended, lit(0, width: 10), mux(x == 1023, x, x + 1))
    row <= mux(ended, mux(long, lit(0, width: 9), row + 1), row)
    seven <= cat(video, seven[6..1])
    place <= mux(ended & long, lit(0, width: 15),
                 mux(write, place + 1, place))

    # Was there anything just after the sync? Then it's a color picture.
    early = (x >= 42) & (x < 98)
    burst <= mux(ended & long, lit(0, width: 1), burst | (early & video))
    color <= mux(ended & long, burst, color)
  end
end
