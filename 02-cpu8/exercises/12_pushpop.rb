require_relative 'change'

change('12_cpu.rb', 'PushesA', [
  ["    returns = code == 0xd\n",
   "    returns = code == 0xd\n    puts_a = ir == 0xf6\n    gets_a = ir == 0xf7\n"],
  ['(calls & (sp == 0)) | (returns & (sp == 0xff))',
   '((calls | puts_a) & (sp == 0)) | ((returns | gets_a) & (sp == 0xff))'],
  ['mux(calls, PUSH, mux(returns, POP,',
   'mux(calls | puts_a, PUSH, mux(returns | gets_a, POP,'],
  ['changes_a = loads | now |', 'changes_a = loads | gets_a | now |'],
  ['mux(loads, data, sum)', 'mux(loads | gets_a, data, sum)'],
  ['mux(state == PUSH, pc[7..0], acc)', 'mux((state == PUSH) & calls, pc[7..0], acc)']
])
# Put 5 and 6 on the stack, spoil A, and take them back.
code = [0xf9, 0, 0x20]
main = [0xa0, 5, 0xf6, 0xa0, 6, 0xf6, 0xa0, 0, 0xf7, 0x2c, 0xf7, 0x2d, 0xf0]
memory = fill(0 => code, 0x20 => main)
run(PushesA.new, memory)
raise 'wrong instruction' unless memory[12, 2] == [6, 5]
memory = fill(0 => [0xc0, 0x03, 0xf0, 0xc0, 0x06, 0xd0, 0xa0, 0x77, 0xd0])
match(PushesA.new, memory)
puts 'ok'
