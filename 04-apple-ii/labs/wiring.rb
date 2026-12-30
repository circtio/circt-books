require_relative '24_board'
require 'json'

# The pins of the machines in this book, for the appendix
TYPES = [AppleII, Scan, Screen, Ram, Rom, Receiver, Keyboard, Switches,
         Knobs, Printer, DiskCard, Drive, Television]
result = TYPES.to_h do |type|
  sides = %i[in out].map do |side|
    type._ports.select { |port| port.direction == side }
        .to_h { |port| [port.name, port.width] }
  end
  [type.name, {type: type.name, inputs: sides[0], outputs: sides[1]}]
end
puts JSON.pretty_generate(result)
