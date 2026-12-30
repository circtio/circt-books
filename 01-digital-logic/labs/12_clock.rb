require_relative '04_pins'

def edge(unit, **values)
  drive(unit, **values, clk: 0)
  yield if block_given?
  drive(unit, clk: 1)
end

class SynchronousBit < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  input :en
  input :d
  output :q

  sequential clock: :clk, reset: :rst, reset_kind: :sync,
             reset_values: {q: 0} do
    q <= mux(en, d, q)
  end
end

if $PROGRAM_NAME == __FILE__
  kinds = [
    ['DFlipFlop', H::DFlipFlop.new],
    ['Register', H::Register.new(width: 1)],
    ['SynchronousBit', SynchronousBit.new]
  ]
  kinds.each do |name, unit|
    edge(unit, rst: 1, en: 1, d: 1)
    check(unit, q: 0)
    edge(unit, rst: 0)
    check(unit, q: 1)
    drive(unit, d: 0)
    check(unit, q: 1)
    edge(unit, en: 0)
    check(unit, q: 1)

    drive(unit, clk: 0)
    drive(unit, rst: 1)
    puts "#{name} before the edge: #{unit.get_output(:q)}"
    drive(unit, clk: 1)
    puts "#{name} after the edge: #{unit.get_output(:q)}"
  end
end
