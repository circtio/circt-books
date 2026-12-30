require 'circt'

# The picture may begin anywhere on the map: scx to the right, scy down.
class Screen < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :tick, width: 9
  input :line, width: 8
  input :scy, width: 8
  input :scx, width: 8
  input :bgp, width: 8
  output :box, width: 13
  input :data, width: 8
  output :dot, width: 2
  output :shift
  output :latch
  output :top

  # The fetcher
  wire :drawing
  wire :stage, width: 3
  wire :across, width: 5
  wire :number, width: 8
  wire :low, width: 8
  wire :high, width: 8
  # The queue
  wire :queue_low, width: 8
  wire :queue_high, width: 8
  wire :left, width: 4
  wire :drop, width: 3
  wire :position, width: 8

  wire :moves
  wire :shown
  wire :loads
  wire :finished

  behavior do
    moves <= drawing & (left != 0)
    shown <= moves & (drop == 0)
    ready = (stage == 5) | (stage == 6)
    loads <= drawing & ready & ((left == 0) | ((left == 1) & moves))
    finished <= shown & (position == 159)

    row = local(:row, line + scy, width: 8)
    column = (across + scx[7..3])[4..0]
    number_box = cat(lit(6, width: 3), row[7..3], column)
    tile_box = cat(lit(0, width: 1), number, row[2..0], stage[2])
    box <= mux(stage[2..1] == 0, number_box, tile_box)

    color = cat(queue_high[7], queue_low[7])
    dot <= case_select(color, {1 => bgp[3..2], 2 => bgp[5..4], 3 => bgp[7..6]},
                       default: bgp[1..0])
    shift <= shown
    latch <= finished
    top <= (line == 153)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    drawing: 0, stage: 0, across: 0, number: 0, low: 0, high: 0,
    queue_low: 0, queue_high: 0, left: 0, drop: 0, position: 0
  } do
    begins = (tick == 79) & (line < 144)
    drawing <= mux(begins, lit(1, width: 1), drawing & ~finished)

    # The fetcher: number, low byte, high byte, two ticks each. Then it
    # waits in stage 6 until the queue has room.
    stage <= mux(begins | loads, lit(0, width: 3),
             mux(stage == 6, stage, stage + 1))
    across <= mux(begins, lit(0, width: 5), across + loads)
    number <= mux(stage == 1, data, number)
    low <= mux(stage == 3, data, low)
    newest = mux(stage == 5, data, high)
    high <= newest

    # The queue
    queue_low <= mux(loads, low, mux(moves, queue_low << 1, queue_low))
    queue_high <= mux(loads, newest, mux(moves, queue_high << 1, queue_high))
    left <= mux(begins, lit(0, width: 4),
            mux(loads, lit(8, width: 4), left - moves))
    drop <= mux(begins, scx[2..0], mux(moves & (drop != 0), drop - 1, drop))
    position <= mux(begins, lit(0, width: 8), position + shown)
  end
end
