require_relative '../../labs/01/12_clock'

class Toggle < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  input :t
  output :q

  sequential clock: :clk, reset: :rst, reset_values: {q: 0} do
    q <= q ^ t
  end
end

unit = Toggle.new
edge(unit, rst: 1, t: 0)
drive(unit, rst: 0)
[[1, 1], [1, 0], [0, 0], [1, 1], [0, 1]].each do |t, q|
  edge(unit, t: t)
  check(unit, q: q)
end
puts 'ok'
