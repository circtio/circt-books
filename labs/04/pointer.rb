require_relative 'pins'

cpu = Apple::CPU6502.new('pointer')
drive(cpu, clk: 0, reset: 1, enable: 1, nmi_n: 1, irq_n: 1, so_n: 1, di: 0)
pulse(cpu, :clk)
cpu.set_input(:reset, 0)
ram = Array.new(65_536, 0)
ram[0xfffc, 2] = [0, 2]
ram[0x00ff] = 0xf0
ram[0x0000] = 4
ram[0x0100] = 9
ram[0x0200, 9] = [0xa9, 0xc1, 0xa0, 0x27, 0x91, 0xff, 0x4c, 6, 2]
bus = []
15.times do |step|
  addr, write, d = outs(cpu, :addr, :we, :do_out)
  ram[addr] = d if write == 1
  bus << [addr, write]
  puts format('%2d %04X %s %02X', step, addr, write == 1 ? 'W' : 'R', ram[addr])
  cpu.set_input(:di, ram[addr])
  pulse(cpu, :clk)
end
expected = [[0xff, 0], [0, 0], [0x417, 0], [0x517, 1]]
raise 'addressing' unless bus.each_cons(4).include?(expected)
raise 'write' unless ram.values_at(0x417, 0x517, 0x0a17) == [0, 0xc1, 0]
