require_relative '../../01-digital-logic/labs/12_clock'

class CarryAdder < CIRCT::Component
  input :a, width: 8
  input :m, width: 8
  input :c
  input :subtract
  output :sum, width: 8
  output :carry

  behavior do
    right = local(:right, mux(subtract, ~m, m), width: 8)
    total = local(:total, cat(lit(0, width: 1), a) +
                          cat(lit(0, width: 1), right) + c, width: 9)
    sum <= total[7..0]
    carry <= total[8]
  end
end

if $PROGRAM_NAME == __FILE__
  adder = CarryAdder.new
  [[0xf8, 0x19, 0, 0], [0x03, 0x01, 1, 0],
   [0x11, 0x19, 1, 1], [0x05, 0x01, 0, 1], [0x05, 0x01, 1, 1]].each do |a, m, c, subtract|
    drive(adder, a: a, m: m, c: c, subtract: subtract)
    sign = subtract == 1 ? '-' : '+'
    puts format('%02X %s %02X, carry in %d: %02X, carry out %d',
                a, sign, m, c, *read(adder, :sum, :carry))
  end
end
