require 'circt'
require_relative '../../03-mos-6502/labs/08_fast'

# Eight numbers, each moved by one place more than the one before, or 0.
# Four adders make four of them, two more make two, and one makes the sum.
class Tree < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :a, width: 8
  input :b, width: 8
  output :product, width: 16

  behavior do
    rows = 8.times.map do |i|
      parts = [lit(0, width: 8 - i), a & b[i].replicate(8)]
      parts << lit(0, width: i) if i > 0
      local(:"row#{i}", cat(*parts), width: 16)
    end
    round = 0
    while rows.length > 1
      rows = rows.each_slice(2).with_index.map do |(x, y), i|
        local(:"sum#{round}_#{i}", (x + y)[15..0], width: 16)
      end
      round += 1
    end
    product <= rows[0]
  end
end

with_simulator(Tree) do |s|
  256.times do |a|
    256.times do |b|
      s.poke(:a, a)
      s.poke(:b, b)
      s.evaluate
      raise "#{a} * #{b}" if s.peek(:product) != a * b
    end
  end
end
puts 'all 65536 products are right'
