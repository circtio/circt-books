require_relative 'board'

code = MOS::Assembler.new.assemble(<<~'ASM', START)
  SEC
  ROL $40
  ROR $41
  ASL $42
  LSR $43
  INC $44
  DEC $45
  LDA #$81
  ROR A
  BRK
ASM
b = boot(code) { |m| m.load_program([0x80, 2, 0xff, 1, 0xff, 0], 64) }
events = []
operations = []
96.times do
  s, addr, rw, value = sample(b, :state, :addr, :rw, :byte)
  break if s == 1 && b.mem.read(addr).zero?
  if (7..9).cover?(s) && (s == 7 || events.size.odd?)
    operations << [s, b.get_output(:reg_p) & 1]
  end
  if s == 7 || rw.zero?
    actual = rw == 1 ? b.get_output(:reply) : value
    events << [s, addr, actual]
  end
  edge(b)
end
events.each { |r| puts format('%02X %04X %02X', *r) }
p sample(b, :reg_pc, :reg_a, :reg_p)
p b.mem.dump(0x40, 6)
old = [0x80, 2, 0xff, 1, 0xff, 0]
new_bytes = [1, 0x81, 0xfe, 0, 0, 0xff]
gold = 6.times.flat_map do |i|
  [[7, 64 + i, old[i]], [9, 64 + i, new_bytes[i]]]
end
expected = [1, 1, 0, 1, 1, 1].flat_map { |c| [7, 8, 9].product([c]) }
raise operations.inspect unless operations == expected
raise unless events == gold && b.mem.dump(64, 6) == new_bytes
raise unless sample(b, :reg_pc, :reg_a, :reg_p) == [0x8010, 0xc0, 0xa5]
