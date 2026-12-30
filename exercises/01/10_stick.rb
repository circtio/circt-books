require_relative '../../labs/01/09_signed'

class StickyAdd < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  output :sum, width: 8

  behavior do
    s = local(:s, a + b, width: 8)
    over = local(:over, (a[7] ^ s[7]) & (b[7] ^ s[7]), width: 1)
    limit = local(:limit, mux(a[7], lit(0x80, width: 8), lit(0x7f, width: 8)),
                  width: 8)
    sum <= mux(over, limit, s)
  end
end

unit = StickyAdd.new
values = [0, 1, 2, 0x19, 0x3f, 0x40, 0x7e, 0x7f, 0x80, 0x81, 0xc0, 0xf8, 0xff]
values.each do |a|
  values.each do |b|
    total = signed(a, 8) + signed(b, 8)
    total = 127 if total > 127
    total = -128 if total < -128
    drive(unit, a: a, b: b)
    check(unit, sum: total % 256)
  end
end
puts 'ok'
