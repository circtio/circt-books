require_relative 'pins'
table = Apple::CPU6502::OPCODE_TABLE
raise 'shape' unless table.size == 256 && table.all? { |x| x.bit_length <= 48 }
[0x4c, 0xad, 0x10, 0x9d].each do |op|
  puts format('%02X => %012X', op, table[op])
end
raise 'LDA control' unless table[0xad] == 0x0000_8000_0d11
raise 'STA control' unless table[0x9d] == 0x0000_0424_0c00

cpu = Apple::CPU6502.new('processor')
drive(cpu, clk: 0, reset: 1, enable: 1, nmi_n: 1, irq_n: 1, so_n: 1, di: 0)
pulse(cpu, :clk)
cpu.set_input(:reset, 0)
mem = Array.new(65_536, 0)
mem[0xfffc, 4] = [0, 2, 0, 4]
code = [
  0xa9, 9,          # LDA #9
  0xf8, 0x18,       # SED, CLC
  0x69, 1,          # ADC #1
  0x8d, 0x10, 3,    # STA $0310
  0x48, 0x68,       # PHA, PLA
  0x00, 0xea        # BRK, padding byte
]
mem[0x0200, code.size] = code
writes = []
29.times do |step|
  addr, we, byte, a, p = outs(cpu, :addr, :we, :do_out, :debug_a, :debug_p)
  state = probe(cpu, :cpu_state)
  if we == 1
    mem[addr] = byte
    writes << [addr, byte]
  end
  puts format('%2d %2d %04X %s %02X A=%02X P=%02X',
              step, state, addr, we == 1 ? 'W' : 'R', mem[addr], a, p)
  raise 'IRQ vector' if step == 28 && addr != 0x0400
  cpu.set_input(:di, mem[addr])
  pulse(cpu, :clk)
end
raise 'ADC or PHA' unless writes.take(2) == [[0x0310, 10], [0x01fd, 10]]
puts format('BRK status went to %04X', writes.last.first)
raise 'BRK sequence changed' unless writes.drop(2) ==
  [[0x01fd, 2], [0x01fc, 13], [0x020d, 0x3c]]
