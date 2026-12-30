require_relative 'change'

bottom = [0x1b, 0x3c, 0x2b, 0x1a, 0x4d, 0x2a, 0x90, 0xf0]
memory = fill(0 => bottom, 10 => [3, 0, 7, 1])
cycles = match(CPU.new, memory).length
raise 'wrong product' unless memory[11] == 21
memory = fill(0 => bottom, 10 => [0, 0, 7, 1])
match(CPU.new, memory, limit: 10_000)
puts "#{cycles} cycles, 0 x 7 = #{memory[11]}", 'ok'
