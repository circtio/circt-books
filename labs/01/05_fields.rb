require_relative '04_pins'

class Fields < CIRCT::Component
  input :data, width: 8
  output :high, width: 4
  output :low, width: 4
  output :swapped, width: 8
  output :top_bit

  behavior do
    high <= data[7..4]
    low <= data[3..0]
    swapped <= cat(data[3..0], data[7..4])
    top_bit <= data[7]
  end
end

if $PROGRAM_NAME == __FILE__
  unit = Fields.new
  256.times do |x|
    h = x / 16
    l = x % 16
    drive(unit, data: x)
    check(unit, high: h, low: l, swapped: 16 * l + h, top_bit: x / 128)
  end
  puts 'All 256 bytes checked'

  unit.set_input(:data, 298)
  unit.propagate
  puts "298 arrived as #{unit.inputs.fetch(:data).get}"
end
