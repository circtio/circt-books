require 'circt'

# Two knobs. Touching C070 starts both timers, and a timer runs for as
# long as its knob says. C064 and C065 have bit 7 set while it does.
class Knobs < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :last
  input :touched
  input :addr, width: 8
  input :knob0, width: 8
  input :knob1, width: 8
  input :button0
  input :button1
  output :answer
  wire :eleven, width: 4
  wire :passed, width: 8

  behavior do
    answer <= case_select(addr[2..0], {
      1 => button0, 2 => button1, 4 => passed < knob0, 5 => passed < knob1
    }, default: lit(0, width: 1))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    eleven: 0, passed: 255
  } do
    start = touched & (addr[7..4] == 7)
    around = eleven == 10
    step = last & around & (passed != 255)
    eleven <= mux(start | (last & around), lit(0, width: 4),
                  mux(last, eleven + 1, eleven))
    passed <= mux(start, lit(0, width: 8), mux(step, passed + 1, passed))
  end
end
