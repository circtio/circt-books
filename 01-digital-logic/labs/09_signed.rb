require_relative '04_pins'

def signed(x, width)
  x[width - 1] == 1 ? x - (1 << width) : x
end

if $PROGRAM_NAME == __FILE__
  zero = H::ZeroExtend.new(in_width: 8, out_width: 16)
  sign = H::SignExtend.new(in_width: 8, out_width: 16)
  256.times do |x|
    drive(zero, a: x)
    drive(sign, a: x)
    check(zero, y: x)
    check(sign, y: signed(x, 8) % 65536)
  end
  puts '256 bytes extended both ways'

  compare = H::Comparator.new(width: 4)
  16.times do |a|
    16.times do |b|
      drive(compare, a: a, b: b, signed_cmp: 0)
      check(compare, gt: a > b ? 1 : 0, eq: a == b ? 1 : 0)
      x = signed(a, 4)
      y = signed(b, 4)
      drive(compare, a: a, b: b, signed_cmp: 1)
      check(compare, gt: x > y ? 1 : 0, eq: x == y ? 1 : 0)
    end
  end
  puts '256 pairs compared both ways'
end
