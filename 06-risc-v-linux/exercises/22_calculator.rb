require_relative '../labs/21_desk'
require_relative '../labs/22_board'
require_relative '../labs/10_c'

from = %w[start.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('../../exercises/22_calculator', march: 'rv32im', from: from)})
computer.type("12*7\n5-19\n1000/7\n\n")
computer.go(1000) until computer.look(:stopped) == 1
computer.go(3000)
puts computer.news
