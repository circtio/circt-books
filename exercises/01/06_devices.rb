require_relative '../../labs/01/04_pins'

class Devices < CIRCT::Component
  input :address, width: 2
  input :write
  output :write0
  output :write1
  output :refused

  behavior do
    write0 <= write & ~address[1] & ~address[0]
    write1 <= write & ~address[1] & address[0]
    refused <= write & address[1]
  end
end

unit = Devices.new
4.times do |a|
  [0, 1].each do |w|
    drive(unit, address: a, write: w)
    check(unit, write0: a == 0 ? w : 0, write1: a == 1 ? w : 0,
          refused: a > 1 ? w : 0)
  end
end
puts 'ok'
