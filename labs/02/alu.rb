require_relative 'pins'

add = HD::FullAdder.new('bit')
alu = HD::ALU.new('unit', width: 8)
def ripple(cell, a, b, carry)
  sum = 0
  8.times do |k|
    drive(cell, a: a[k], b: b[k], cin: carry)
    bit, carry = read(cell, :sum, :cout)
    sum |= bit << k
  end
  [sum, carry]
end

samples = [0, 1, 2, 3, 15, 16, 127, 128, 254, 255]
n = 0
samples.product(samples).each do |a, b|
  addend, carry = ripple(add, a, b, 0)
  diff, no_borrow = ripple(add, a, 255 ^ b, 1)
  raise unless (carry << 8) + addend == a + b
  raise unless diff == (a - b) % 256 && no_borrow == (a >= b ? 1 : 0)
  expected = {
    0 => [addend, carry], 1 => [diff, 1 - no_borrow],
    2 => [a & b, 0], 3 => [a | b, 0], 4 => [a ^ b, 0], 5 => [a ^ 255, 0],
    11 => [(a * b) % 256, a * b > 255 ? 1 : 0],
    12 => [b.zero? ? 0 : a / b, b.zero? ? 1 : 0]
  }
  expected.each do |op, (word, flag)|
    drive(alu, op: op, a: a, b: b, cin: 0)
    got = read(alu, :result, :cout, :zero, :negative)
    want = [word, flag, word.zero? ? 1 : 0, word[7]]
    raise [op, a, b, got, want].inspect unless got == want
    n += 1
  end
end
puts "#{n} ALU combinations passed"
[ [127, 1], [255, 1], [128, 128] ].each do |a, b|
  drive(alu, a: a, b: b, op: 0)
  p [a, b, *read(alu, :result, :cout, :zero, :overflow)]
end
