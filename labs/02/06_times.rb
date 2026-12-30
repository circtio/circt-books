require_relative '06_cpu'

program = [
  0x1a, #  0  load box 10, the number of times left
  0x89, #  1  if it's zero, jump to 9
  0x1b, #  2  load box 11, the total
  0x3c, #  3  add box 12
  0x2b, #  4  store it in box 11
  0x1a, #  5  load box 10
  0x4d, #  6  subtract box 13, which holds 1
  0x2a, #  7  store it in box 10
  0xb1, #  8  jump to 1
  0xf0  #  9  stop
]
[[3, 7], [0, 7], [20, 20]].each do |times, number|
  memory = fill(0 => program, 10 => [times, 0, number, 1])
  log = match(CPU.new, memory, limit: 1000)
  instructions = log.count { |row| row[0] == FETCH }
  puts "#{times} x #{number}: #{memory[11]}, " \
       "#{instructions} instructions, #{log.length} cycles"
  raise 'wrong product' unless memory[11] == times * number % 256
end
