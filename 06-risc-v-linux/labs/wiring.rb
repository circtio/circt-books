require_relative '34_board'
require 'json'

# The pins of the circuits in this book, for the appendix
TYPES = [Board, Processor, Core, Fetch, Expand, Decoder, Registers, Alu, MulDiv, Csr,
         Tlb, Walker, Cache, Arbiter, Dram, Serial, LetterQueue, Terminal,
         Timer, Plic, Disk]
result = TYPES.to_h do |type|
  sides = %i[in out].map do |side|
    type._ports.select { |port| port.direction == side }
        .to_h { |port| [port.name, port.width] }
  end
  [type.name, {type: type.name, inputs: sides[0], outputs: sides[1]}]
end
puts JSON.pretty_generate(result)
