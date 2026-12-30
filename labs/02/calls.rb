require_relative 'bus'

# CALL 0006 -> CALL 0012 -> LDI 77 -> RET -> RET -> HLT
s = Socket8.new([0xc6, 0xf0])
s.ram[6, 3] = [0xc0, 0x12, 0xd0]
s.ram[0x12, 3] = [0xa0, 0x77, 0xd0]
steps = s.run(40)
events = steps.select { |r| [8, 9].include?(r[1]) }
events.each { |r| p r.values_at(0, 1, 4, 6, 7, 8, 9) }
raise 'order' unless events.map { |r| r[6] } == [255, 254, 254, 255]
raise 'links' unless s.ram[254, 2] == [8, 1]
raise 'unwind' unless steps.last[0, 5] == [1, 255, 0x77, 0, 255]

empty = Socket8.new([0xd0])
e = empty.run(6)
raise 'underflow' unless e.size == 4 && e.last[4] == 255 && e.last[0] == 0

far = Socket8.new([0xf9, 1, 0x10])
far.ram[0x110, 3] = [0xc0, 0x28, 0xf0]
far.ram[0x28] = 0xd0
far.ram[0x12] = 0xf0
far.run(24)
p [far.ram[255], far.sample.first]
raise 'one-byte return' unless far.sample.first == 0x12

# Redirect the low-page return to the intended continuation.
bridge = Socket8.new([0xf9, 1, 0x10])
bridge.ram[0x110, 3] = [0xc0, 0x28, 0xf0]
bridge.ram[0x28] = 0xd0
bridge.ram[0x12, 3] = [0xf9, 1, 0x12]
bridge.run(26)
raise 'continuation' unless bridge.sample.first == 0x112
