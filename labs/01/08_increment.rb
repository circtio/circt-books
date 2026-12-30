require_relative '04_pins'

class NextByte < CIRCT::Component
  input :data, width: 8
  output :wrapped, width: 8
  output :full, width: 9

  behavior do
    n = local(:n, data + lit(1, width: 8), width: 9)
    wrapped <= n[7..0]
    full <= n
  end
end

if $PROGRAM_NAME == __FILE__
  unit = NextByte.new
  256.times do |x|
    drive(unit, data: x)
    check(unit, full: x + 1, wrapped: (x + 1) % 256)
  end
  drive(unit, data: 255)
  puts "255 + 1: full #{unit.get_output(:full)}, wrapped #{unit.get_output(:wrapped)}"
end
