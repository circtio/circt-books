require_relative '02_pins'

def edge(unit, **values)
  drive(unit, **values, clk: 0)
  yield if block_given?
  drive(unit, clk: 1)
end

class SynchronousBit < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :d
  input :clk
  input :rst
  input :en
  output :q
  sequential clock: :clk, reset: :rst, reset_kind: :sync,
             reset_values: {q: 0} do
    q <= mux(en, d, q)
  end
end

if $PROGRAM_NAME == __FILE__
  [H::DFlipFlop, H::DFlipFlopAsync, H::Register, SynchronousBit].each do |type|
    u = type.new
    edge(u, rst: 1, en: 1, d: 1)
    check(u, q: 0)
    edge(u, rst: 0) { check(u, q: 0) }
    check(u, q: 1)
    drive(u, clk: 1, d: 0)
    check(u, q: 1)
    edge(u, en: 0)
    check(u, q: 1)
    check(u, qn: 0) if u.outputs.key?(:qn)
    drive(u, clk: 0)
    drive(u, rst: 1)
    held = type == SynchronousBit ? 1 : 0
    check(u, q: held)
    drive(u, clk: 1)
    check(u, q: 0)
    check(u, qn: 1) if u.outputs.key?(:qn)
    puts "#{type.name.split('::').last} reset low phase #{held}, rising 0"
  end
end
