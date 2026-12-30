require_relative 'pins'

pc = RV::ProgramCounter.new('pc')
dec = RV::CompressedDecoder.new('expand')
edge(pc, rst: 1, pc_we: 0, pc_next: 0)
edge(pc, rst: 0, pc_we: 0, pc_next: 12)
raise unless pc.get_output(:pc).zero?

short = A.c_li(10, 7).first
wide = A.addi(11, 10, -3)
bytes = [short, wide, 0].pack('vVv') + "\0\0"
[[0, 2, A.addi(10, 0, 7)], [2, 4, wide], [6, 2, 0x7ff0_0073]].each do
  |addr, size, instruction|
  raise unless pc.get_output(:pc) == addr
  window = bytes.byteslice(addr, 4).unpack1('V')
  drive(dec, inst_word: window)
  op, step = sample(dec, :inst_out, :pc_step)
  puts format('%d  %08x  %08x  +%d', addr, window, op, step)
  raise unless [op, step] == [instruction, size]
  edge(pc, pc_next: addr + step, pc_we: 1)
end
