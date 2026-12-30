require_relative '../labs/03_tiles'

arrow = %w[
  ...#....
  ..##....
  .#o#####
  #ooooooo
  .#o#####
  ..##....
  ...#....
  ........
]
bytes = tile_bytes(arrow)
# To the right: turn every byte around.
right = bytes.map { |byte| 8.times.sum { |i| byte[i] << (7 - i) } }
puts tile_rows(right), ''
# Upside down: the pairs of bytes in the opposite order
puts tile_rows(bytes.each_slice(2).to_a.reverse.flatten)
