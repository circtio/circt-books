require_relative '21_desk'
require_relative '25_board'
require_relative '10_c'

SWITCHING = %w[start.S switch.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('two', march: 'rv32im_zicsr', from: SWITCHING)})
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
