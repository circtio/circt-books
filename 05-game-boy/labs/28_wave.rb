require 'circt'

# A voice that plays 32 numbers from a small memory at FF30
class Wave < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :reg, width: 3
  input :we
  input :table_we
  input :table_box, width: 4
  input :din, width: 8
  input :beat_length
  output :level, width: 4
  output :on
  output :says, width: 8
  output :table_says, width: 8

  wire :power
  wire :quiet, width: 2
  wire :period, width: 11
  wire :uses_length
  wire :half
  wire :count, width: 11
  wire :step, width: 5
  wire :length, width: 9
  wire :begins

  memory :table, depth: 16, width: 8
  wire :box, width: 4
  sync_write :table, clock: :clk, enable: :table_we, addr: :table_box, data: :din
  async_read :table_says, from: :table, addr: :box

  behavior do
    begins <= we & (reg == 4) & din[7]
    box <= mux(on, step[4..1], table_box)
    number = local(:number, mux(step[0], table_says[3..0], table_says[7..4]),
                   width: 4)
    louder = case_select(quiet, {
      1 => number, 2 => cat(lit(0, width: 1), number[3..1]),
      3 => cat(lit(0, width: 2), number[3..2])
    }, default: lit(0, width: 4))
    level <= mux(on, louder, lit(0, width: 4))
    says <= case_select(reg, {
      0 => cat(power, lit(127, width: 7)),
      2 => cat(lit(1, width: 1), quiet, lit(31, width: 5)),
      4 => cat(lit(1, width: 1), uses_length, lit(63, width: 6))
    }, default: lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    power: 0, quiet: 0, period: 0, uses_length: 0, half: 0, count: 0,
    step: 0, length: 0, on: 0
  } do
    power <= mux(we & (reg == 0), din[7], power)
    quiet <= mux(we & (reg == 2), din[6..5], quiet)
    uses_length <= mux(we & (reg == 4), din[6], uses_length)
    period <= mux(we & (reg == 3), cat(period[10..8], din),
              mux(we & (reg == 4), cat(din[2..0], period[7..0]), period))
    half <= ~half
    full = half & (count == 2047)
    count <= mux(begins | full, period, count + half)
    step <= mux(begins, lit(0, width: 5), step + full)
    ends = beat_length & uses_length & (length == 1)
    length <= mux(we & (reg == 1), lit(256, width: 9) - din,
              mux(begins & (length == 0), lit(256, width: 9),
              mux(beat_length & uses_length & (length != 0), length - 1,
                  length)))
    on <= mux(begins, power, on & power & ~ends)
  end
end
