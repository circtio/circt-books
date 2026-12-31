require_relative '21_desk'
require_relative '22_board'
require_relative '10_c'

WITH_SERIAL = %w[start.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('echo', march: 'rv32im', from: WITH_SERIAL)})
computer.go(5000)
print computer.news
computer.type("A man, a plan\n")
until computer.look(:stopped) == 1
  computer.go(1000)
  print computer.news
end
computer.go(5000)
print computer.news
puts "#{computer.ticks} ticks, #{computer.look(:count)} instructions"
