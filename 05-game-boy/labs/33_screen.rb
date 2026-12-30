require_relative '22_finder'

# The screen of Chapter 23 with palettes, and a second picture memory
# that says how each tile of the background should look
class Screen < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :tick, width: 9
  input :line, width: 8
  input :last
  # The registers that a program can set
  input :control, width: 8
  input :scy, width: 8
  input :scx, width: 8
  input :wy, width: 8
  input :wx, width: 8
  # The two memories
  output :box, width: 13
  input :data, width: 8
  input :data_two, width: 8
  output :pair, width: 7
  input :first, width: 8
  input :other, width: 8
  # The glass
  output :paint, width: 6
  output :shift
  output :latch
  output :top
  output :drawing

  # Fetching the background, and its queue
  wire :stage, width: 3
  wire :across, width: 5
  wire :number, width: 8
  wire :low, width: 8
  wire :high, width: 8
  wire :style, width: 8
  wire :queue_style, width: 4
  wire :queue_low, width: 8
  wire :queue_high, width: 8
  wire :left, width: 4
  wire :drop, width: 3
  wire :position, width: 8
  wire :in_window
  wire :window_row, width: 8
  wire :reached

  # Fetching an object, and its queue
  wire :job, width: 3
  wire :tile, width: 8
  wire :look, width: 8
  wire :obj_low, width: 8
  wire :obj_queue_low, width: 8
  wire :obj_queue_high, width: 8
  wire :obj_paint_0, width: 8
  wire :obj_paint_1, width: 8
  wire :obj_paint_2, width: 8
  wire :obj_behind, width: 8

  # Wires that the clocked block needs too
  wire :moves
  wire :shown
  wire :loads
  wire :enters_window
  wire :finished
  wire :found
  wire :fetches
  wire :ready
  wire :done

  instance :finder, Finder
  wire :looking
  wire :hit
  wire :obj_number, width: 6
  wire :obj_row, width: 4
  wire :tall
  %i[clk rst tick line tall position done].each { |name| port name => [:finder, name] }
  port :first => [:finder, :y]
  port :other => [:finder, :x]
  port [:finder, :looking] => :looking
  port [:finder, :hit] => :hit
  port [:finder, :number] => :obj_number
  port [:finder, :row] => :obj_row

  behavior do
    tall <= control[2]

    # An object begins here: the queues have to wait.
    found <= drawing & hit & control[1] & (drop == 0) & ~enters_window
    ready <= (stage[2] & (stage[0] | stage[1])) # 5 or 6
    fetches <= found & ready & (left != 0)
    done <= fetches & (job == 5)
    obj_line = obj_row ^ mux(look[6], cat(tall, lit(7, width: 3)), lit(0, width: 4))
    obj_tile = cat(tile[7..1], mux(tall, obj_line[3], tile[0]))

    # The background
    enters_window <= drawing & control[5] & reached & ~in_window &
                     (drop == 0) & (left != 0) & (position == wx + 1)
    moves <= drawing & (left != 0) & ~found & ~enters_window
    shown <= moves & (drop == 0) & (position > 7)
    loads <= drawing & ready & ((left == 0) | ((left == 1) & moves)) &
             ~enters_window
    finished <= shown & (position == 167)

    # What's asked of the memories
    bg_row = local(:bg_row, mux(in_window, window_row, line + scy), width: 8)
    bg_column = mux(in_window, across, (across + scx[7..3])[4..0])
    map = mux(in_window, control[6], control[3])
    number_box = cat(lit(3, width: 2), map, bg_row[7..3], bg_column)
    tile_box = cat(~(control[4] | number[7]), number,
                   bg_row[2..0] ^ style[6].replicate(3), stage[2])
    obj_box = cat(lit(0, width: 1), obj_tile, obj_line[2..0], job[2])
    box <= mux(fetches & (job != 0), obj_box,
           mux(stage[2..1] == 0, number_box, tile_box))
    pair <= mux(looking, cat(tick[6..1], lit(0, width: 1)),
                cat(obj_number, lit(1, width: 1)))

    # The dot
    bg = local(:bg, cat(queue_high[7], queue_low[7]), width: 2)
    obj = local(:obj, cat(obj_queue_high[7], obj_queue_low[7]), width: 2)
    in_front = ~control[0] | (~obj_behind[7] & ~queue_style[3]) | (bg == 0)
    wins = (obj != 0) & in_front
    paint <= mux(wins,
                 cat(lit(1, width: 1), obj_paint_2[7], obj_paint_1[7],
                     obj_paint_0[7], obj),
                 cat(lit(0, width: 1), queue_style[2..0], bg))
    shift <= shown
    latch <= finished
    top <= (line == 153)
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    drawing: 0, stage: 0, across: 0, number: 0, low: 0, high: 0, style: 0, queue_style: 0,
    queue_low: 0, queue_high: 0, left: 0, drop: 0, position: 0,
    in_window: 0, window_row: 0, reached: 0,
    job: 0, tile: 0, look: 0, obj_low: 0, obj_queue_low: 0, obj_queue_high: 0,
    obj_paint_0: 0, obj_paint_1: 0, obj_paint_2: 0, obj_behind: 0
  } do
    begins = (tick == 79) & (line < 144)
    drawing <= mux(begins, lit(1, width: 1), drawing & ~finished & control[7])

    # The fetcher: number, low byte, high byte, two ticks each. Then it
    # waits in stage 6 until the queue has room.
    restart = begins | enters_window
    stage <= mux(restart | loads, lit(0, width: 3),
             mux(stage == 6, stage, stage + 1))
    # The first tile of a line lies to the left of the glass.
    across <= mux(begins, lit(31, width: 5),
              mux(enters_window, lit(0, width: 5),
              mux(loads, across + 1, across)))
    number <= mux(stage == 1, data, number)
    style <= mux(stage == 1, data_two, style)
    turn = ->(byte) { cat(*(0..7).map { |i| byte[i] }) }
    bg_byte = mux(style[3], data_two, data)
    bg_arriving = mux(style[5], turn.(bg_byte), bg_byte)
    low <= mux(stage == 3, bg_arriving, low)
    newest = mux(stage == 5, bg_arriving, high)
    high <= newest

    # The queue
    queue_low <= mux(loads, low, mux(moves, queue_low << 1, queue_low))
    queue_high <= mux(loads, newest, mux(moves, queue_high << 1, queue_high))
    queue_style <= mux(loads, cat(style[7], style[2..0]), queue_style)
    left <= mux(restart, lit(0, width: 4),
            mux(loads, lit(8, width: 4), left - moves))
    drop <= mux(begins, scx[2..0], mux(moves & (drop != 0), drop - 1, drop))
    position <= mux(begins, lit(0, width: 8),
                position + (moves & (drop == 0)))

    # The window
    in_window <= mux(begins, lit(0, width: 1), in_window | enters_window)
    reached <= mux(line == 153, lit(0, width: 1), reached | (line == wy))
    window_row <= mux(line == 153, lit(0, width: 8),
                      window_row + (finished & in_window))

    # The object: two ticks for its number and looks, two for each byte
    job <= mux(fetches & ~done, job + 1, lit(0, width: 3))
    tile <= mux(job == 1, first, tile)
    look <= mux(job == 1, other, look)
    obj_byte = mux(look[3], data_two, data)
    arriving = mux(look[5], turn.(obj_byte), obj_byte)
    obj_low <= mux(job == 3, arriving, obj_low)
    taken = obj_queue_low | obj_queue_high
    mix = lambda do |queue, fresh|
      moved = mux(moves, queue << 1, queue)
      mux(begins, lit(0, width: 8),
          mux(done, (queue & taken) | (fresh & ~taken), moved))
    end
    obj_queue_low <= mix.(obj_queue_low, obj_low)
    obj_queue_high <= mix.(obj_queue_high, arriving)
    obj_paint_0 <= mix.(obj_paint_0, look[0].replicate(8))
    obj_paint_1 <= mix.(obj_paint_1, look[1].replicate(8))
    obj_paint_2 <= mix.(obj_paint_2, look[2].replicate(8))
    obj_behind <= mix.(obj_behind, look[7].replicate(8))
  end
end
