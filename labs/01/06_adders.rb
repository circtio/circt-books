require_relative '02_pins'

class PairSum < CIRCT::Component
  input :a
  input :b
  output :sum
  output :cout
  instance :parity, H::XorGate
  instance :carry, H::AndGate
  port :a => [[:parity, :a0], [:carry, :a0]]
  port :b => [[:parity, :a1], [:carry, :a1]]
  port [:parity, :y] => :sum
  port [:carry, :y] => :cout
end

class ColumnSum < CIRCT::Component
  input :a
  input :b
  input :cin
  output :sum
  output :cout
  instance :first, PairSum
  instance :second, PairSum
  instance :join_carries, H::OrGate
  port :a => [:first, :a]
  port :b => [:first, :b]
  port [:first, :sum] => [:second, :a]
  port :cin => [:second, :b]
  port [:first, :cout] => [:join_carries, :a0]
  port [:second, :cout] => [:join_carries, :a1]
  port [:second, :sum] => :sum
  port [:join_carries, :y] => :cout
end

halves = [PairSum.new, H::HalfAdder.new]
full = [ColumnSum.new, H::FullAdder.new]
[0, 1].repeated_permutation(3) do |a, b, c|
  halves.each do |adder|
    drive(adder, a: a, b: b)
    check(adder, sum: (a + b) % 2, cout: (a + b) / 2)
  end
  full.each do |adder|
    drive(adder, a: a, b: b, cin: c)
    check(adder, sum: (a + b + c) % 2, cout: (a + b + c) / 2)
  end
  puts "#{a}#{b}#{c} -> #{read(full.first, :cout, :sum).join}"
end
