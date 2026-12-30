require_relative '../../labs/01/04_pins'

class ShiftAny < CIRCT::Component
  input :x, width: 8
  input :by, width: 3
  output :y, width: 8

  behavior do
    one = local(:one, mux(by[0], cat(x[6..0], lit(0, width: 1)), x), width: 8)
    two = local(:two, mux(by[1], cat(one[5..0], lit(0, width: 2)), one), width: 8)
    y <= mux(by[2], cat(two[3..0], lit(0, width: 4)), two)
  end
end

unit = ShiftAny.new
256.times do |x|
  8.times do |by|
    drive(unit, x: x, by: by)
    check(unit, y: (x * 2**by) % 256)
  end
end
puts '2048 shifts checked'
