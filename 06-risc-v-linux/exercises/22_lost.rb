require_relative '../labs/21_desk'
require_relative '../labs/22_board'
require_relative '../labs/10_c'

from = %w[start.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('../../exercises/22_lost', march: 'rv32im', from: from)})
computer.go(200) until computer.look(:stopped) == 1
text = computer.news
puts text
puts "#{text.length} of 108 letters"
