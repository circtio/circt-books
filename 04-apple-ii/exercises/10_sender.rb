require_relative '../labs/10_receiver'
require_relative '../../03-mos-6502/labs/08_fast'

# Sends a byte in the way of a keyboard. A bit lasts for 1192 ticks.
class Sender < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :start
  input :code, width: 8
  output :key_clk
  output :key_data
  output :busy
  wire :bits, width: 11
  wire :left, width: 4
  wire :time, width: 11

  behavior do
    busy <= (left != 0)
    key_data <= bits[0] | (left == 0)
    # Low in the middle of a bit, so that the data has time to settle
    key_clk <= ~((left != 0) & (time >= 298) & (time < 894))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    bits: 0x7ff, left: 0, time: 0
  } do
    parity = ~(0..7).map { |i| code[i] }.reduce { |a, b| a ^ b }
    begins = start & (left == 0)
    over = time == 1191
    bits <= mux(begins, cat(lit(1, width: 1), parity, code, lit(0, width: 1)),
                mux(over, cat(lit(1, width: 1), bits[10..1]), bits))
    left <= mux(begins, lit(11, width: 4),
                mux(over & (left != 0), left - 1, left))
    time <= mux(begins | over, lit(0, width: 11), time + 1)
  end
end

class Pair < CIRCT::Component
  input :clk
  input :rst
  input :start
  input :code, width: 8
  output :busy
  output :got, width: 8
  output :fresh
  wire :clk_wire
  wire :data_wire
  instance :sender, Sender
  instance :receiver, Receiver
  port :clk => [[:sender, :clk], [:receiver, :clk]]
  port :rst => [[:sender, :rst], [:receiver, :rst]]
  port :start => [:sender, :start]
  port :code => [:sender, :code]
  port [:sender, :busy] => :busy
  port [:sender, :key_clk] => :clk_wire
  port [:sender, :key_data] => :data_wire
  port :clk_wire => [:receiver, :key_clk]
  port :data_wire => [:receiver, :key_data]
  port [:receiver, :code] => :got
  port [:receiver, :fresh] => :fresh
end

with_simulator(Pair) do |s|
  s.poke(:start, 0).poke(:rst, 1).step(:clk)
  s.poke(:rst, 0)
  good = (0..255).count do |code|
    s.poke(:code, code).poke(:start, 1).step(:clk)
    s.poke(:start, 0)
    came = 0
    (11 * 1192 + 10).times do
      s.step(:clk).evaluate
      came += 1 if s.peek(:fresh) == 1
    end
    came == 1 && s.peek(:got) == code
  end
  puts "#{good} bytes out of 256 came through"
end
