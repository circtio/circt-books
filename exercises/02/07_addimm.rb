require_relative 'change'

change('07_cpu.rb', 'AddsNow', [
  ['mux(now | (ir == 0x11)', 'mux(now | (ir == 0xf4) | (ir == 0x11)'],
  ['(state == EXECUTE) & (reads | now)',
   '(state == EXECUTE) & (reads | now | (ir == 0xf4))'],
  ['data <= mux(state == READ, mem_data_in, data)',
   'data <= mux((state == READ) | (state == OPERAND1), mem_data_in, data)']
])
memory = fill(0 => [0xa0, 0xf8, 0xf4, 0x19, 0xf4, 0x19, 0x21, 0x40, 0xf0])
log = run(AddsNow.new, memory)
raise 'wrong sum' unless memory[0x40] == 42 && log.length == 19
plain = fill(0 => [0x1a, 0x3b, 0x4c, 0x2d, 0x11, 0x0d, 0xf0], 10 => [5, 6, 7])
match(AddsNow.new, plain)
puts 'ok'
