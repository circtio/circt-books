require_relative 'bus'

def operation(bytes, a, b, want, zero, at = 14)
  model = Socket8.new([0xa0, a] + bytes + [0xf0])
  model.ram[at] = b
  rows = model.run(18)
  result = rows.last.values_at(2, 3)
  raise [bytes, a, b, result].inspect unless result == [want, zero]
  raise 'store' if rows.any? { |r| r[8] == 1 }
  [*result, rows.size - 1]
end

[
  [[0x1e], 5, 0, 0, 1],
  [[0x11, 0x80], 9, 45, 45, 0, 0x80],
  [[0x3e], 254, 2, 0, 1],
  [[0x4e], 3, 4, 255, 0],
  [[0x5e], 0xaa, 0x55, 0, 1],
  [[0x6e], 0xaa, 0x55, 255, 0],
  [[0x7e], 0xaa, 0xff, 0x55, 0],
  [[0xf2], 0xff, 37, 0, 1],
  [[0xf1, 14], 32, 8, 0, 1],
  [[0xee], 255, 8, 31, 0],
  [[0xee], 255, 0, 0, 1],
  [[0xf3, 14], 37, 37, 37, 1],
  [[0xf3, 14], 0, 37, 0, 0],
  [[0x08], 0, 99, 0, 1],
  [[0xff], 50, 99, 50, 0]
].each do |args|
  puts '%02X  %02X %d %d' % [args.first.first, *operation(*args)]
end

# A direct store at 0x00 overwrites its own first opcode after it ran.
s = Socket8.new([0xa0, 0x94, 0x21, 0, 0xf0])
s.run(15)
raise 'extended store' unless s.ram[0] == 0x94
