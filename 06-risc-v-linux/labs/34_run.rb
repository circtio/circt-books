require_relative '34_desk'
require_relative '34_board'
require_relative '10_c'

bytes = program('disk', march: 'rv32im', from: %w[start.S serial.c tools.c divide.c])
sector = "This was on the disk.\n".ljust(512, "\0")
computer = Computer.new(Board, {0x8000_0000 => bytes}).insert(("\0" * 512 + sector).bytes)
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
