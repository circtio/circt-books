require_relative '05_cpu'

# 9 - 9 = 0, then 9 - 9 - 1 = 255, and an instruction that does nothing.
program = [0x1a, 0x4a, 0x2c, 0x4b, 0x00, 0x2d, 0xf0]
memory = fill(0 => program, 10 => [9, 1])
log = match(CPU.new, memory)
puts "boxes 12 and 13: #{memory[12]} #{memory[13]}, #{log.length} cycles"
raise 'wrong' unless memory[12, 2] == [0, 255]
