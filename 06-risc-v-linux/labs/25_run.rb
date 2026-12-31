require_relative '21_desk'
require_relative '25_board'
require_relative '10_c'

WITH_SERIAL = %w[start.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('clock', march: 'rv32im_zicsr', from: WITH_SERIAL)})
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
