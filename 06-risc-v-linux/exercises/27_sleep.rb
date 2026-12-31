require_relative '../labs/21_desk'
require_relative '../labs/27_board'
require_relative '../labs/10_c'

from = %w[machine.S switch_s.S serial.c tools.c divide.c]
bytes = program('../../exercises/27_sleep', march: 'rv32im_zicsr', from: from)
computer = Computer.new(Board, {0x8000_0000 => bytes}).run
puts computer.go(5000).news, "#{computer.ticks} ticks"
