require_relative '03_sum'
require 'circt/examples/mos6502'

# A third 6502. It was made to give the right answers, and not to keep
# time. It comes with a testbench of its own, called Harness.
MOS = CIRCT::Examples::MOS6502
memory = MOS::Memory.new('memory')
assemble(SUM).each do |start, bytes|
  bytes.each_with_index { |byte, i| memory.write(start + i, byte) }
end
memory.load_program([0x00, 0x02], 0xfffc)
machine = MOS::Harness.new(memory)
cycles = 0
until memory.read(0x40) == 42
  machine.clock_cycle
  cycles += 1
  raise 'still running' if cycles > 1000
end
puts "the third design stores 42 after #{cycles} cycles"

model = Model.new(fill(assemble(SUM)), 0x0200)
model.step until model.memory[0x40] == 42
puts "a real 6502 would have done it after #{model.log.length}"
