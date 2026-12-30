require_relative '04_fetch'

image = [0x76, 0x3e, 0x5a, 0x76]
cpu = processor
drive(cpu, int_n: 0)
12.times { t_step(cpu, image) }
got = read(cpu, :debug_pc, :debug_acc)
raise got.inspect unless got == [2, 0x3e]

cpu = processor
12.times { t_step(cpu, image) }
raise 'no halt' unless read(cpu, :debug_pc, :halt_n) == [1, 0]
drive(cpu, int_n: 0)
8.times { t_step(cpu, image) }
got = read(cpu, :debug_pc, :debug_acc)
raise got.inspect unless got == [3, 0x5a]

cpu = processor
drive(cpu, int_n: 0)
code = [0xfb, 0xf3, 0x3e, 0x71] # EI, DI, LD A,$71
16.times { t_step(cpu, code) }
raise 'DI' unless read(cpu, :debug_pc, :debug_acc) == [4, 0x71]
puts 'Pending at HALT loads 3E. Late wake loads 5A. DI cancels EI.'
