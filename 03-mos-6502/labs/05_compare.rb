require_relative '../../01-digital-logic/labs/12_clock'

class Compare < CIRCT::Component
  input :a, width: 8
  input :m, width: 8
  output :n
  output :z
  output :c
  output :v

  behavior do
    total = local(:total, cat(lit(0, width: 1), a) + cat(lit(0, width: 1), ~m) +
                          lit(1, width: 9), width: 9)
    n <= total[7]
    z <= (total[7..0] == 0)
    c <= total[8]
    v <= (a[7] ^ m[7]) & (a[7] ^ total[7])
  end
end

def as_signed(byte)
  byte > 127 ? byte - 256 : byte
end

if $PROGRAM_NAME == __FILE__
  compare = Compare.new
  puts '  a  m   N Z C V'
  [[5, 3], [3, 5], [5, 5], [0xff, 1], [0x80, 1]].each do |a, m|
    drive(compare, a: a, m: m)
    puts format(' %02X %02X   %d %d %d %d', a, m, *read(compare, :n, :z, :c, :v))
  end

  numbers = (0..255).step(5).to_a + [127, 128]
  numbers.product(numbers).each do |a, m|
    drive(compare, a: a, m: m)
    n, z, c, v = read(compare, :n, :z, :c, :v)
    raise 'equal' if (z == 1) != (a == m)
    raise 'less' if (c == 0) != (a < m)
    raise 'less, with signs' if (n != v) != (as_signed(a) < as_signed(m))
  end
  puts "#{numbers.length**2} pairs, and all three questions are answered correctly"
end
