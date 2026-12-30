require_relative '../../labs/01/12_clock'

class Press < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  input :button
  output :before
  output :pressed

  sequential clock: :clk, reset: :rst, reset_values: {before: 0} do
    before <= button
  end

  behavior do
    pressed <= button & ~before
  end
end

unit = Press.new
edge(unit, rst: 1, button: 0)
drive(unit, rst: 0)
[[0, 0], [1, 1], [1, 0], [1, 0], [0, 0], [1, 1], [0, 0]].each do |b, p|
  edge(unit, button: b) { check(unit, pressed: p) }
end
puts 'ok'
