require_relative '../labs/34_desk'
require_relative '../labs/34_board'
require_relative '../labs/10_c'
require_relative '../labs/09_change'

# A decoder that has never heard of multiplying
change('32_decoder.rb', 'Decoder', 'PoorDecoder', {
  '(f7 == 0) | (f7 == 1) | ((f7 == 0x20)' => '(f7 == 0) | ((f7 == 0x20)',
  'maths <= sums & (f7 == 1)' => 'maths <= lit(0, width: 1)'
})
change('33_core.rb', 'Core', 'PoorCore', {':decoder, Decoder,' => ':decoder, PoorDecoder,'})
change('34_processor.rb', 'Processor', 'PoorProcessor', {':core, Core,' => ':core, PoorCore,'})
change('34_board.rb', 'Board', 'PoorBoard', {':processor, Processor,' => ':processor, PoorProcessor,'})

from = %w[start.S switch.S serial.c tools.c divide.c]
[['the circuit', Board, []], ['the firmware', PoorBoard, []],
 ['a subroutine', PoorBoard, ['-DSUBROUTINE']]].each do |how, type, flags|
  name = "../../exercises/41_multiply#{'-sub' if flags.any?}"
  bytes = program(name, *flags, march: 'rv32ima_zicsr', from: from)
  computer = Computer.new(type, {0x8000_0000 => bytes}).run
  puts format('%-13s %7d ticks: %s', how, computer.ticks, computer.go(8000).news)
end
