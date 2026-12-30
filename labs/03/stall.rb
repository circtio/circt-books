require_relative 'trace'

cpu = MOS::CPU.new('raw').cache_combinational_behavior!(static_expressions: true)
h = MOS::Harness.new(nil, cpu: cpu)
h.load_program(IMAGE, START)
before = snapshot(cpu)
h.clock_cycle(rdy: 0)
after = snapshot(cpu)
raise 'state changed' unless [before[:state], after[:state]] == [1, 1]
raise 'counter' unless before[:cycle_count] == after[:cycle_count]
raise 'PC' unless after[:reg_pc] == START + 1 && after[:opcode] == IMAGE[0]
h.clock_cycle
raise 'second byte' unless cpu.get_output(:opcode) == IMAGE[1]
puts format('Raw fetch consumed %02X then %02X',
            after[:opcode], cpu.get_output(:opcode))

# A raw ready pause in a write state repeats the action at a new SP.
cpu = MOS::CPU.new('raw_push')
cpu.cache_combinational_behavior!(static_expressions: true)
h = MOS::Harness.new(nil, cpu: cpu)
h.load_program(IMAGE, START)
4.times { h.clock_cycle }
before = snapshot(cpu)
h.clock_cycle(rdy: 0)
after = snapshot(cpu)
raise unless before.values_at(:state, :addr, :write) == [14, 0x1fd, 0x80]
raise unless after.values_at(:state, :addr, :write) == [14, 0x1fc, 0x80]
raise unless h.memory.read(0x1fd) == 0x80
h.clock_cycle
raise unless h.memory.read(0x1fc) == 0x80
puts 'Raw write repeated 80 at 01FD and 01FC'

b = boot { |m| m.load_program(VALUES, DATA_BASE) }
4.times { edge(b) }
stopped = snapshot(b)
raise unless stopped.values_at(:state, :addr, :write) == [14, 0x1fd, 0x80]
3.times do
  edge(b, run: 0)
  raise 'held state' unless snapshot(b) == stopped
  raise 'early write' unless b.mem.read(0x1fd) == 0
end
edge(b, run: 1)
raise 'decrement' unless b.get_output(:reg_sp) == 0xfc
raise 'write' unless b.mem.read(0x1fd) == 0x80
100.times do
  break if b.get_output(:halted) == 1
  edge(b)
end
raise unless b.mem.read(0x40) == 42 && b.get_output(:cycle_count) == 98
puts 'Three withheld edges, one push, result 2A'
