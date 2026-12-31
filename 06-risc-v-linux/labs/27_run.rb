require_relative '21_desk'
require_relative '27_board'
require_relative '10_c'

KERNEL = %w[machine.S switch_s.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('kernel', march: 'rv32im_zicsr', from: KERNEL)})
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
