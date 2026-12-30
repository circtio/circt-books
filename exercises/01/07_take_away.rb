require_relative '../../labs/01/04_pins'

class TakeAway < CIRCT::Component
  input :a
  input :b
  input :borrowed
  output :digit
  output :borrow

  behavior do
    digit <= a ^ b ^ borrowed
    borrow <= (~a & b) | (~a & borrowed) | (b & borrowed)
  end
end

unit = TakeAway.new
[0, 1].each do |a|
  [0, 1].each do |b|
    [0, 1].each do |c|
      total = a - b - c
      drive(unit, a: a, b: b, borrowed: c)
      check(unit, digit: total % 2, borrow: total < 0 ? 1 : 0)
      puts "#{a} #{b} #{c} -> #{read(unit, :borrow, :digit).join(' ')}"
    end
  end
end
