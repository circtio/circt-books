require_relative 'change'

program = [0x1a, 0x2c, 0x1b, 0x2a, 0x1c, 0x2b, 0xf0]
memory = fill(0 => program, 10 => [3, 8])
match(CPU.new, memory)
raise 'not swapped' unless memory[10, 2] == [8, 3]
puts 'ok'
