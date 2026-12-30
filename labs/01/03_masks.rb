require_relative '02_pins'

[3, 8, 13].each do |bits|
  mask = (1 << bits) - 1
  units = [H::BitwiseAnd, H::BitwiseOr, H::BitwiseXor, H::BitwiseNot]
  a_and_b, a_or_b, a_xor_b, inv = units.map { |u| u.new(width: bits) }
  [0, 1, mask, 0xf8 & mask].each do |a|
    b = 0x19 & mask
    [a_and_b, a_or_b, a_xor_b].each { |u| drive(u, a: a, b: b) }
    drive(inv, a: a)
    check(a_and_b, y: a & b)
    check(a_or_b, y: a | b)
    check(a_xor_b, y: a ^ b)
    check(inv, y: mask - a)
  end
  puts "width #{bits}, mask #{mask}"
end
