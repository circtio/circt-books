require 'circt'

# A picture made of tiles, by the clock: eight ticks for each of them
class Screen < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :tick, width: 9
  input :line, width: 8
  input :bgp, width: 8
  output :box, width: 13
  input :data, width: 8
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  wire :number, width: 8
  wire :low, width: 8
  wire :high, width: 8
  wire :queue_low, width: 8
  wire :queue_high, width: 8
  wire :in_picture
  wire :time, width: 9

  behavior do
    in_picture <= (line < 144)
    time <= tick - 80
    number_box = cat(lit(6, width: 3), line[7..3], time[7..3])
    tile_box = cat(lit(0, width: 1), number, line[2..0], time[2])
    box <= mux(time[2..1] == 0, number_box, tile_box)

    color = cat(queue_high[7], queue_low[7])
    dot <= case_select(color, {1 => bgp[3..2], 2 => bgp[5..4], 3 => bgp[7..6]},
                       default: bgp[1..0])
    # The first tile is ready after eight ticks.
    shift <= in_picture & (tick >= 88) & (tick < 248)
    latch <= in_picture & (tick == 248)
    top <= (line == 153)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    number: 0, low: 0, high: 0, queue_low: 0, queue_high: 0
  } do
    part = time[2..0]
    number <= mux(part == 1, data, number)
    low <= mux(part == 3, data, low)
    high <= mux(part == 5, data, high)
    queue_low <= mux(part == 7, low, queue_low << 1)
    queue_high <= mux(part == 7, high, queue_high << 1)
  end
end
