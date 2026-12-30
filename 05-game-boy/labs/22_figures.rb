require_relative '03_tiles'

# The left half of a bat, with its wings up and down. The right half is
# the same thing in the mirror.
BAT = <<~'END'.lines.map(&:split).reject(&:empty?).transpose
  ........ ........
  ##.....# .......#
  #o#...## ......##
  #oo#..#o ......#o
  #ooo#.#o ......#o
  #oooo##- ...####-
  #ooooo#- ..#ooo#-
  .#ooooo# .#ooooo#
  .#oooooo #ooooooo
  ..#oo#oo #oooo#oo
  ...##.#o #oo##.#o
  .......# #o#....#
  ......#. ##....#.
  ........ ........
  ........ ........
  ........ ........
END

APPLE = %w[
  ....#...
  .###.##.
  #--oooo#
  #-ooooo#
  #oooooo#
  #oooooo#
  .#oooo#.
  ..####..
]

# As tiles: 0 and 1, 2 and 3 for the bat, and 4 for the apple
def figure_tiles = (BAT + [APPLE]).flat_map { |rows| tile_bytes(rows) }
