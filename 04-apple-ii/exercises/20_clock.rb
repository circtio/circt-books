require 'circt'
require_relative '../../03-mos-6502/labs/08_fast'

# Counts tenths of a second. Reading box 0 also puts the high half aside,
# so that the two belong together.
class ClockCard < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 8
  input :touched
  output :dout, width: 8
  wire :ticks, width: 21
  wire :tenths, width: 16
  wire :high, width: 8

  behavior do
    dout <= mux(addr[0], high, tenths[7..0])
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    ticks: 0, tenths: 0, high: 0
  } do
    tenth = ticks == 1_431_817
    ticks <= mux(tenth, lit(0, width: 21), ticks + 1)
    tenths <= mux(tenth, tenths + 1, tenths)
    high <= mux(touched & ~addr[0], tenths[15..8], high)
  end
end

with_simulator(ClockCard) do |s|
  s.poke(:addr, 0).poke(:touched, 0).poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate
  ticks = 0
  until s.peek(:dout) == 1
    s.step(:clk).evaluate
    ticks += 1
  end
  puts "the first tenth is over after #{ticks} ticks, #{(ticks / 14_318.18).round(3)} ms"
end
