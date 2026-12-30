require_relative 'board'
program = []
[0xc051, 0xc053, 0xc055, 0xc057, 0xc05b, 0xc050, 0xc040, 0xc07f].each do |a|
  program.concat([0x2c, a & 255, a >> 8]) # BIT absolute
end
[0xc060, 0xc061, 0xc068, 0xc800].each_with_index do |a, i|
  program.concat([0xad, a & 255, a >> 8, 0x8d, i, 3]) # LDA, STA
end
program.concat([0x8d, 0x51, 0xc0, 0x8d, 0, 0xd0]) # STA $C051, STA $D000
program.concat([0x4c, program.size, 2])
lab = AppleBench.new(program)
lab.board.set_input(:gameport, 1)
lab.board.set_input(:pd, 0x5a)
changes, writes = [], []
paddle = strobe = false
lab.run(1260) do |t, b|
  bits = probe(b, :soft_switches)
  if changes.last != bits
    puts format('%4d switches=%02X an=%X', t, bits, b.get_output(:an))
    changes << bits
  end
  strobe ||= b.get_output(:stb) == 1
  paddle ||= b.get_output(:pdl_strobe) == 1
  a, w = outs(b, :ram_addr, :ram_we)
  writes << a if w == 1 && a >= 0xc000
end
raise 'switches' unless changes == [0, 1, 3, 7, 15, 47, 46, 47]
raise 'strobes' unless paddle && strobe
raise 'I/O read' unless lab.memory[0x0300, 4] == [128, 0, 128, 0x5a]
raise 'write pulses' unless writes.uniq == [0xc051, 0xd000]
raise 'protection' unless lab.memory.values_at(0xc051, 0xd000) == [0, 0]
