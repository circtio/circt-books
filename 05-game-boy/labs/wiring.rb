require_relative '02_panel'
require_relative '29_board'
require 'json'

# The pins of the machines in this book, for the appendix
TYPES = [Console, GameBoy, Cartridge, SM83, Plans, Alu, Scan, Screen, Finder, Slot,
         VideoRegisters, Interrupts, Buttons, ObjectCopy, Timer, Link, Sound, Square,
         Wave, Noise, Panel]
result = TYPES.to_h do |type|
  sides = %i[in out].map do |side|
    type._ports.select { |port| port.direction == side }
        .to_h { |port| [port.name, port.width] }
  end
  [type.name, {type: type.name, inputs: sides[0], outputs: sides[1]}]
end
puts JSON.pretty_generate(result)
