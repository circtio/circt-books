require_relative '../labs/34_desk'
require_relative '../labs/34_board'
require_relative '../labs/10_c'

bytes = program('../../exercises/34_two', march: 'rv32im', from: %w[start.S serial.c tools.c divide.c])
sectors = ["This is sector 1.\n", "This is sector 2.\n"].map { |text| text.ljust(512, "\0") }
computer = Computer.new(Board, {0x8000_0000 => bytes}).insert(("\0" * 512 + sectors.join).bytes)
puts computer.run.go(5000).news
