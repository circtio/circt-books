require_relative '04_pins'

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

if $PROGRAM_NAME == __FILE__
  half = PairSum.new
  full = ColumnSum.new
  library = H::FullAdder.new
  [0, 1].each do |a|
    [0, 1].each do |b|
      drive(half, a: a, b: b)
      check(half, sum: (a + b) % 2, cout: (a + b) / 2)
      [0, 1].each do |c|
        total = a + b + c
        [full, library].each do |unit|
          drive(unit, a: a, b: b, cin: c)
          check(unit, sum: total % 2, cout: total / 2)
        end
        puts "#{a}#{b}#{c} -> #{read(full, :cout, :sum).join}"
      end
    end
  end
end
