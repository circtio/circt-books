require_relative '../../01-digital-logic/labs/12_clock'

class TensAdder < CIRCT::Component
  input :a, width: 8
  input :m, width: 8
  input :c
  output :sum, width: 8
  output :carry

  behavior do
    units = local(:units, cat(lit(0, width: 1), a[3..0]) +
                          cat(lit(0, width: 1), m[3..0]) + c, width: 5)
    over = local(:over, units > 9, width: 1)
    tens = local(:tens, cat(lit(0, width: 1), a[7..4]) +
                        cat(lit(0, width: 1), m[7..4]) + over, width: 5)
    above = local(:above, tens > 9, width: 1)
    low = local(:low, mux(over, units + 6, units), width: 4)
    high = local(:high, mux(above, tens + 6, tens), width: 4)
    sum <= cat(high, low)
    carry <= above
  end
end

# 42 becomes the byte 42 in hex: a digit in each half
def in_tens(number)
  number / 10 * 16 + number % 10
end

if $PROGRAM_NAME == __FILE__
  adder = TensAdder.new
  [[0x27, 0x15, 0], [0x49, 0x50, 1], [0x99, 0x99, 1]].each do |a, m, c|
    drive(adder, a: a, m: m, c: c)
    puts format('%02X + %02X + %d = %02X, carry %d', a, m, c, *read(adder, :sum, :carry))
  end
  cases = [0, 1].product((0..99).to_a, (0..99).to_a)
  cases.each do |c, a, m|
    drive(adder, a: in_tens(a), m: in_tens(m), c: c)
    total = a + m + c
    check(adder, sum: in_tens(total % 100), carry: total / 100)
  end
  puts "#{cases.length} sums are right"
end
