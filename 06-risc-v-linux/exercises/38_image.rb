IMAGE = File.binread(File.join(ENV.fetch('CIRCT_WORKSPACE'), 'examples/riscv/software/bin/xv6_fs.img'))

def block(number) = IMAGE[1024 * number, 1024]

# An entry: four numbers of 16 bits, the length, and 13 block numbers
def entry(number)
  row = block(32 + number / 16)[64 * (number % 16), 64]
  kind, _, _, links, size, *blocks = row.unpack('s4LL13')
  {kind: kind, links: links, size: size, blocks: blocks}
end

def contents(file)
  list = file[:blocks].first(12)
  list += block(file[:blocks][12]).unpack('L*') if file[:blocks][12] != 0
  list.first((file[:size] + 1023) / 1024).map { |number| block(number) }.join[0, file[:size]]
end

# The directory at the top is number 1. Each name takes 16 bytes.
contents(entry(1)).scan(/.{16}/m).each do |row|
  number, name = row.unpack('SZ14')
  next if number == 0

  file = entry(number)
  puts format('%-14s %d %2d %6d', name, file[:kind], number, file[:size])
end
readme = contents(entry(2))
puts "README: #{readme.lines.length} lines, #{readme.split.length} words, #{readme.length} letters"
