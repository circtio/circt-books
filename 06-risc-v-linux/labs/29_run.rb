require_relative '21_desk'
require_relative '29_board'
require_relative '10_c'

KERNEL = %w[pages.c machine.S switch_s.S serial.c tools.c divide.c]
bytes = program('same', march: 'rv32im_zicsr', from: KERNEL, map: 'table_pages.ld')
computer = Computer.new(Board, {0x8000_0000 => bytes})
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
