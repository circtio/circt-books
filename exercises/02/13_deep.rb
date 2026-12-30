require_relative '../../labs/02/13_random'
require_relative 'change'

change('12_cpu.rb', 'NeverFull',
       [['(calls & (sp == 0))', '(calls & (sp == 256))']])
memory = fill(0 => [0xc0, 0x00])
with_simulator(CPU8) do |theirs|
  with_simulator(NeverFull) do |ours|
    puts difference(ours, theirs, memory.dup, 1200) ||
         'nothing in 1200 cycles'
    wrong = difference(ours, theirs, memory.dup, 1300)
    raise 'not caught' unless wrong
    puts wrong
  end
end
puts 'ok'
