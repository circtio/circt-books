require_relative '04_pins'

[3, 8, 13].each do |bits|
  mask = 2**bits - 1
  and_unit = H::BitwiseAnd.new(width: bits)
  or_unit = H::BitwiseOr.new(width: bits)
  xor_unit = H::BitwiseXor.new(width: bits)
  not_unit = H::BitwiseNot.new(width: bits)
  b = 0x19 & mask
  [0, 1, mask, 0xf8 & mask].each do |a|
    drive(and_unit, a: a, b: b)
    drive(or_unit, a: a, b: b)
    drive(xor_unit, a: a, b: b)
    drive(not_unit, a: a)
    check(and_unit, y: a & b)
    check(or_unit, y: a | b)
    check(xor_unit, y: a ^ b)
    check(not_unit, y: mask - a)
  end
  puts "width #{bits}, mask #{mask}"
end
