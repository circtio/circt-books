# A tile is drawn with four signs, from light to dark.
SIGNS = '.-o#'

# Eight rows of eight signs become 16 bytes: for each row a byte with
# the low bits of its dots, and one with the high bits.
def tile_bytes(rows)
  rows.flat_map do |row|
    colors = row.chars.map { |sign| SIGNS.index(sign) }
    [0, 1].map { |i| colors.reduce(0) { |byte, color| byte * 2 + color[i] } }
  end
end

# And back again
def tile_rows(bytes)
  bytes.each_slice(2).map do |low, high|
    7.downto(0).map { |i| SIGNS[2 * high[i] + low[i]] }.join
  end
end

if $PROGRAM_NAME == __FILE__
  leaf = %w[
    ....####
    ..##--o#
    .#----o#
    .#--o-o#
    #--o--o#
    #-o--o#.
    #o--o##.
    ######..
  ]
  bytes = tile_bytes(leaf)
  leaf.each_with_index do |row, i|
    low, high = bytes[2 * i, 2]
    puts format('%s   low %08b = %02X   high %08b = %02X', row, low, low, high, high)
  end
  raise 'there and back' unless tile_rows(bytes) == leaf
  puts "16 bytes: #{bytes.map { |b| format('%02X', b) }.join(' ')}"
end
