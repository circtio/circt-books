require_relative 'change'

change('08_cpu.rb', 'Relative', [
  ['0x11 => 2, 0x21 => 2,', '0x11 => 2, 0x21 => 2, 0xf5 => 2,'],
  ['{0xf8 => z,', '{0xf5 => 1, 0xf8 => z,'],
  ['target <= mux(',
   "distance = cat(op1[7].replicate(8), op1)\n" \
   '    target <= mux(ir == 0xf5, (pc + distance)[15..0], mux('],
  ['cat(op1, op2), box)', 'cat(op1, op2), box))']
])
# F8 is -8. The PC is at 0208 by then, so the jump goes to 0200.
loop = [0x1a, 0x4d, 0x2a, 0xf8, 0x02, 0x09, 0xf5, 0xf8, 0x00, 0xf0]
memory = fill(0 => [0xf9, 0x02, 0x00], 0x0200 => loop, 10 => [3, 0, 0, 1])
log = run(Relative.new, memory)
route = log.select { |row| row[0] == FETCH && row[2] == 0x0200 }
raise 'wrong count' unless memory[10] == 0 && route.length == 3
puts 'ok'
