require_relative '../labs/03_tiles'
require_relative '../labs/22_picture'
require_relative '../labs/07_letters'

# One tile, looked at from four sides, and a fifth one behind the hill
FISH = %w[
  ........
  ...###..
  #.#ooo#.
  ####o#o#
  #oooooo#
  ###oooo#
  #..####.
  ........
].freeze
video = window_memory([])
video[0x700, 16] = tile_bytes(FISH)
objects = [[40, 20, 0x70, 0], [56, 20, 0x70, 0x20], [40, 36, 0x70, 0x40],
           [56, 36, 0x70, 0x60], [84, 70, 0x70, 0], [100, 70, 0x70, 0x80]]
desk = Pocket.new(Stage, {video__bytes: video}.merge(object_memories(objects)),
                  {control: 0x93, bgp: 0xe4, obp0: 0xe4, obp1: 0xe4})
desk.pictures(2)
desk.save('ex23_four')
