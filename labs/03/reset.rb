require_relative 'image'

cpu = MOS::CPU.new('pins').cache_combinational_behavior!(static_expressions: true)
rom = MOS::Memory.new('rom')
rom.load_program(IMAGE, START)
rom.set_reset_vector(START)
reset(cpu, rdy: 1, irq: 1, nmi: 1)
6.times do |n|
  state, pc, addr = sample(cpu, :state, :reg_pc, :addr)
  raise unless [state, pc, addr] == [0, 0xfffc, 0xfffc]
  puts format('%d %02X %04X %04X', n, state, pc, addr)
  edge(cpu, data_in: rom.read(addr))
end
raise unless sample(cpu, :sync, :reg_pc, :cycle_count) == [1, 0xfffc, 6]

lab = MOS::Harness.new(rom, cpu: cpu)
first = sample(cpu, :sync, :reg_pc, :opcode, :cycle_count)
raise first.inspect unless first == [1, START, 0, 6] && lab.clock_count == 7
lab.clock_cycle
raise unless sample(cpu, :sync, :reg_pc, :opcode) == [0, START + 1, 0x20]
puts 'Harness loaded 8000, first opcode 20'
