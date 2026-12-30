require_relative 'change'

program = [0x1a, 0x89, 0x3b, 0x2b, 0x1a, 0x4d, 0x2a, 0xb1, 0x00, 0xf0]
[[4, 10], [0, 0], [22, 253]].each do |n, want|
  memory = fill(0 => program, 10 => [n, 0, 0, 1])
  match(CPU.new, memory, limit: 2000)
  raise "#{n} gives #{memory[11]}" unless memory[11] == want
end
puts 'ok'
