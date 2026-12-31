require_relative '../labs/21_desk'
require_relative '../labs/29_board'
require_relative '../labs/10_c'

from = %w[pages.c machine.S switch_s.S serial.c tools.c divide.c]
bytes = program('../../exercises/30_swap', march: 'rv32im_zicsr', from: from, map: 'table_pages.ld')
computer = Computer.new(Board, {0x8000_0000 => bytes}).run
puts computer.go(5000).news, "#{computer.ticks} ticks"
