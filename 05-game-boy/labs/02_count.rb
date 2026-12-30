require_relative '02_pins'

class DotCounter < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk_sys
  input :reset
  input :pause
  input :speedup
  output :dot
  output :other
  output :twice
  output :count, width: 4

  instance :divider, GB::SpeedControl
  port :clk_sys => [:divider, :clk_sys]
  port :reset => [:divider, :reset]
  port :pause => [:divider, :pause]
  port :speedup => [:divider, :speedup]
  port [:divider, :ce] => :dot
  port [:divider, :ce_n] => :other
  port [:divider, :ce_2x] => :twice

  sequential clock: :clk_sys, reset: :reset, reset_values: { count: 0 } do
    count <= mux(dot, (count + lit(1, width: 4))[3..0], count)
  end
end

counter = wire_up(DotCounter)
edge(counter, :clk_sys, reset: 1)
samples = []
8.times do
  edge(counter, :clk_sys, reset: 0) do
    samples << read(counter, :dot, :other, :twice)
  end
end
raise 'phase' unless samples[0] == [1, 0, 1] && samples[4] == [0, 1, 1]
raise 'enable count' unless samples.transpose.map(&:sum) == [1, 1, 2]
raise 'ordinary count' unless counter.get_output(:count) == 1
edge(counter, :clk_sys, pause: 1)
raise 'pause' unless read(counter, :dot, :other, :twice, :count) == [0, 0, 0, 1]
15.times { edge(counter, :clk_sys, pause: 0, speedup: 1) }
raise 'wrap' unless read(counter, :dot, :other, :twice, :count) == [1, 0, 1, 0]
puts 'One slow dot, one pause, fifteen fast dots, count = 0'
