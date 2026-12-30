require_relative '../../labs/01/12_clock'

class RandomBits < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  output :q, width: 8

  sequential clock: :clk, reset: :rst, reset_values: {q: 1} do
    q <= cat(q[0] ^ q[2] ^ q[3] ^ q[4], q[7..1])
  end
end

unit = RandomBits.new
edge(unit, rst: 1)
drive(unit, rst: 0)
seen = [unit.get_output(:q)]
254.times do
  edge(unit)
  seen << unit.get_output(:q)
end
printf "%02X %02X %02X %02X %02X %02X\n", *seen.first(6)
puts "#{seen.uniq.size} different values, 0 seen: #{seen.include?(0)}"
edge(unit)
puts "then #{unit.get_output(:q)} again"
