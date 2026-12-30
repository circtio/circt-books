require_relative '11_list'

list = (1..100).to_a
memory = fill(0 => assemble(ADD_UP), 0x0300 => list, 4 => [100],
              14 => [3, 0])
log = run(CPU.new, memory, limit: 10_000)
puts "total #{memory[3]}, #{log.length} cycles"
raise 'wrong total' unless memory[3] == list.sum % 256
