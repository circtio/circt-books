require_relative 'bus'

# The high and low locations do not have to be adjacent.
program = [0x10, 0x31, 0x28, 0xf2, 0x20, 0x72, 0x44, 0xf0]
s = Socket8.new(program)
s.ram[0x31], s.ram[0x28] = 0x82, 0x15
s.ram[0x72], s.ram[0x44] = 0x08, 0x42
s.ram[0x8215] = 0xa5
rows = s.run(24)
hits = rows.select { |r| [10, 11, 12, 13].include?(r[1]) }
hits.each { |r| puts '%02X %04X %d%d %02X' % r.values_at(1, 6, 7, 8, 9) }
addresses = [0x31, 0x28, 0x8215, 0x72, 0x44, 0x0842]
raise 'pointer path' unless hits.map { |r| r[6] } == addresses
raise 'display' unless s.ram[0x0842] == 0x5a

# Use a different address pair on the second execution.
s = Socket8.new(program)
s.ram[0x31], s.ram[0x28] = 0xff, 0xff
s.ram[0x72], s.ram[0x44] = 0x0f, 0x7f
s.ram[0xffff] = 0xab
s.run(24)
raise 'top address' unless s.ram[0x0f7f] == 0x54
