require_relative '05_cpu'

program = [0x1a, 0x3b, 0x3c, 0x2d, 0xf0]
memory = fill(0 => program, 10 => [0xf8, 0x19, 0x19, 0x55])
log = match(CPU.new, memory)
show(log)
puts "#{log.length} cycles, box 13 holds #{memory[13].to_s(16).upcase}"
raise 'wrong sum' unless memory[13] == 42
