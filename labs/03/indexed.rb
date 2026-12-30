require_relative 'board'

code = MOS::Assembler.new.assemble(<<~'ASM', START)
  LDX #$02
  LDY #$03
  LDA ($FD,X)
  STA ($FF),Y
  STX $01,Y
  STY $03,X
  JMP ($12FF)
ASM
b = boot(code) do |m|
  m.write(0xff, 0xfe)
  m.write(0x00, 0x02)
  m.write(0x100, 0x55)
  m.write(0x02fe, 0x6a)
  m.write(0x12ff, 0x23)
  m.write(0x1200, 0x81)
  m.write(0x1300, 0x42)
end
pointers = []
writes = []
60.times do
  state, addr, byte = sample(b, :state, :addr, :byte)
  break if state == 1 && addr == 0x8123
  pointers << addr if [5, 6].include?(state)
  writes << [addr, byte] if b.get_output(:rw).zero?
  edge(b)
end
raise unless pointers == [255, 0, 255, 0, 0x12ff, 0x1200]
raise writes.inspect unless writes == [[0x301, 0x6a], [4, 2], [5, 3]]
raise unless sample(b, :sync, :reg_pc) == [1, 0x8123]
raise unless b.mem.read(0x301) == 0x6a && b.mem.read(0x1300) == 0x42
puts pointers.map { |a| format('%04X', a) }.join(' ')
writes.each { |a, v| puts format('%04X <- %02X', a, v) }
