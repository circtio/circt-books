require 'circt'

# FF51 to FF55: carry blocks of 16 bytes into the picture memory while
# the processor waits. Either all at once, or one block after each line.
class Carrier < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  # The end of the drawing in a line
  input :rests
  # A good moment for the processor to be stopped
  input :pause
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  output :carrying
  output :from, width: 16
  output :to, width: 13
  output :puts
  wire :blocks, width: 7
  wire :active
  wire :by_line
  wire :waits
  wire :second
  wire :before

  behavior do
    dout <= mux(addr == 0x55, cat(~active, blocks), lit(0xff, width: 8))
    puts <= carrying & second
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    from: 0, to: 0, blocks: 127, active: 0, by_line: 0, waits: 0,
    carrying: 0, second: 0, before: 0
  } do
    starts = we & (addr == 0x55)
    stops = starts & active & ~din[7]
    begins = starts & ~stops
    before <= rests
    # Another block is due. It waits until the processor has finished
    # its cycle.
    due = (begins & ~din[7]) | (active & by_line & rests & ~before)
    waits <= (waits | due) & ~(waits & pause) & ~stops
    last = second & (from[3..0] == 15)
    more = active & ~by_line & (blocks != 0)
    carrying <= mux(waits & pause, lit(1, width: 1), carrying & ~(last & ~more))
    second <= carrying & ~second
    from <= mux(we & (addr == 0x51), cat(din, from[7..0]),
            mux(we & (addr == 0x52), cat(from[15..8], din[7..4], lit(0, width: 4)),
            mux(puts, from + 1, from)))
    to <= mux(we & (addr == 0x53), cat(din[4..0], to[7..0]),
          mux(we & (addr == 0x54), cat(to[12..8], din[7..4], lit(0, width: 4)),
          mux(puts, to + 1, to)))
    blocks <= mux(begins, din[6..0], mux(last, blocks - 1, blocks))
    active <= mux(starts, ~stops, active & ~(last & (blocks == 0)))
    by_line <= mux(starts, din[7], by_line)
  end
end
