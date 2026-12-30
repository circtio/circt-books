require_relative '../../labs/01/09_signed'

class Size < CIRCT::Component
  input :x, width: 8
  output :size, width: 8
  output :no_answer

  behavior do
    negative = local(:negative, x[7], width: 1)
    other = local(:other, ~x + lit(1, width: 8), width: 8)
    size <= mux(negative, other, x)
    no_answer <= (x == lit(0x80, width: 8))
  end
end

unit = Size.new
256.times do |x|
  s = signed(x, 8)
  drive(unit, x: x)
  check(unit, size: s < 0 ? -s : s, no_answer: s == -128 ? 1 : 0)
end
puts "80 gives #{(drive(unit, x: 0x80); unit.get_output(:size))}"
