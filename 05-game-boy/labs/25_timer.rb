require 'circt'

# FF04 to FF07: a counter that always runs, and one that can be set
class Timer < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :enable
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  output :full
  output :time, width: 16
  wire :count, width: 8
  wire :again, width: 8
  wire :how, width: 3
  wire :level
  wire :before
  wire :over

  behavior do
    bit = case_select(how[1..0], {1 => time[3], 2 => time[5], 3 => time[7]},
                      default: time[9])
    level <= bit & how[2]
    dout <= case_select(addr, {
      4 => time[15..8], 5 => count, 6 => again, 7 => cat(lit(31, width: 5), how)
    }, default: lit(0xff, width: 8))
    full <= enable & over
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    time: 0, count: 0, again: 0, how: 0, before: 0, over: 0
  } do
    time <= mux(enable, mux(we & (addr == 4), lit(0, width: 16), time + 4), time)
    before <= mux(enable, level, before)
    falls = before & ~level
    sum = cat(lit(0, width: 1), count) + falls
    over <= mux(enable, sum[8], over)
    count <= mux(enable, mux(we & (addr == 5), din,
             mux(over, again, sum[7..0])), count)
    again <= mux(we & (addr == 6), din, again)
    how <= mux(we & (addr == 7), din[2..0], how)
  end
end
