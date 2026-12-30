require_relative '../../labs/01/12_clock'

# The scanner takes its step from a constant called `one`.
# Making that an input is all that's needed.
class Walk < CIRCT::Component
  input :clk
  input :rst
  input :launch
  input :take
  input :base, width: 8
  input :stride, width: 8
  output :address, width: 8
  wire :start, width: 16
  wire :step, width: 16
  wire :pc, width: 16

  instance :cursor, H::ProgramCounter
  port :clk => [:cursor, :clk]
  port :rst => [:cursor, :rst]
  port :launch => [:cursor, :load]
  port :take => [:cursor, :en]
  port :start => [:cursor, :d]
  port :step => [:cursor, :inc]
  port [:cursor, :q] => :pc

  behavior do
    start <= cat(lit(0, width: 8), base)
    step <= cat(lit(0, width: 8), stride)
    address <= pc[7..0]
  end
end

unit = Walk.new
edge(unit, rst: 1, launch: 0, take: 0, base: 0, stride: 0)
drive(unit, rst: 0)
[0, 1, 2, 4].each do |stride|
  edge(unit, launch: 1, take: 0, base: 0xf8, stride: stride)
  seen = [unit.get_output(:address)]
  4.times do
    edge(unit, launch: 0, take: 1)
    seen << unit.get_output(:address)
  end
  puts "stride #{stride}: #{seen.join(' ')}"
end
