require_relative '02_pins'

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
  cmp = H::Comparator.new(width: 4)
  [0, 1].product((0..15).to_a, (0..15).to_a).each do |mode, a, b|
    drive(cmp, a: a, b: b, signed_cmp: mode)
    x, y = mode.zero? ? [a, b] : [signed(a, 4), signed(b, 4)]
    check(cmp, eq: x == y ? 1 : 0, gt: x > y ? 1 : 0, lt: x < y ? 1 : 0,
          gte: x >= y ? 1 : 0, lte: x <= y ? 1 : 0)
  end
  puts '256 extension pairs, 512 comparisons'
end
