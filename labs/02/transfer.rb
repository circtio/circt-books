require_relative 'board'

def from_logic(bytes)
  image = [0x1a, 0x3b, 0x3c, 0x2d, 0xf0] + Array.new(5, 0) + bytes
  machine = Board8.new('arithmetic')
  machine.install(image)
  rows = machine.collect(24)
  sum = bytes.sum % 256
  writes = rows.select { |v| v[8] == 1 }
  raise 'transfer' unless writes.map { |v| [v[6], v[9]] } == [[13, sum]]
  raise 'cell' unless machine.cell(13) == sum
  raise 'termination' unless rows.size == 19 && rows.last[0] == 4
  raise 'Z' unless rows.last[3] == (sum.zero? ? 1 : 0)
  puts '%02X %02X %02X -> %02X  Z=%d' % [*bytes, sum, rows.last[3]]
end

from_logic([0xf8, 0x19, 0x19])
from_logic([0xfd, 3, 0])
from_logic([0xfd, 2, 0])
