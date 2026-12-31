require 'circt'

# A clock that everybody can read, and an alarm
class Timer < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  EVERY = 5                      # ticks until the time goes on by one
  input :clk
  input :rst
  input :we
  input :at, width: 16
  input :din, width: 32
  output :dout, width: 32
  output :time, width: 64
  output :irq
  wire :alarm, width: 64
  wire :count, width: 3
  behavior do
    dout <= case_select(at, {
      0x4000 => alarm[31..0], 0x4004 => alarm[63..32], 0xbff8 => time[31..0], 0xbffc => time[63..32]
    }, default: lit(0, width: 32))
  end
  sequential clock: :clk, reset: :rst,
             reset_values: {time: 0, alarm: 0xffff_ffff_ffff_ffff, count: 0, irq: 0} do
    goes = count == EVERY - 1
    count <= mux(goes, lit(0, width: 3), count + 1)
    time <= (time + goes)[63..0]
    alarm <= cat(mux(we & (at == 0x4004), din, alarm[63..32]),
                 mux(we & (at == 0x4000), din, alarm[31..0]))
    irq <= (time >= alarm)
  end
end
