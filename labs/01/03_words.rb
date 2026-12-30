require_relative '02_pins'

class Fields < CIRCT::Component
  input :data, width: 8
  output :high, width: 4
  output :low, width: 4
  output :swapped, width: 8
  output :negative
  output :next_byte, width: 8
  output :full, width: 9

  behavior do
    high <= data[7..4]
    low <= data[3..0]
    swapped <= cat(data[3..0], data[7..4])
    negative <= data[7]
    n = local(:incremented, data + lit(1, width: 8), width: 9)
    next_byte <= n[7..0]
    full <= n
  end
end

unit = Fields.new('fields')
256.times do |x|
  drive(unit, data: x)
  hi, lo = x.divmod(16)
  check(unit, high: hi, low: lo, swapped: 16 * lo + hi, negative: hi / 8,
        next_byte: (x + 1) % 256, full: x + 1)
end
puts '256 byte patterns'
unit.set_input(:data, 0x12a)
unit.propagate
check(unit, high: 2, low: 10, next_byte: 43)
puts "Raw input wire contains #{unit.inputs.fetch(:data).get}"
