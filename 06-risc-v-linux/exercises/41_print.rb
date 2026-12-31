require_relative '../labs/41_tree'

tree = our_board(memory: 32 << 20, files: 0x81a0_0000..0x81a1_0000, orders: 'console=ttyS0')
bytes = Tree.new(tree).bytes
puts "#{bytes.length} bytes"
at = bytes.pack('C*').index('ns16550a')
(at - 32..at + 11).each_slice(4) do |four|
  row = bytes[four[0], 4]
  puts format('%4d  %s  %s', four[0], row.map { |b| format('%02x', b) }.join(' '),
              row.map { |b| b.between?(32, 126) ? b.chr : '.' }.join)
end
