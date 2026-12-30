require_relative '03_tiles'
require_relative '../../04-apple-ii/labs/04_font'

# Tiles for a landscape. Above each of them is its sign in the map.
DRAWN_TILES = <<~'END'
  (        [        )        /        \        =        #
  ........ -------- ........ .......# #....... ##.##.## ooooooo#
  .....--- -------- --...... ......#o o#...... ooo#oooo o#oooooo
  ...----- -------- ----.... .....#oo oo#..... o-oo-o-o oooo-ooo
  ..------ -------- -----... ....#o-o o-o#.... oooooooo ooooooo#
  .------- -------- ------.. ...#ooo- -ooo#... o#ooo#oo oo#ooooo
  .------- -------- ------.. ..#o-ooo ooo-o#.. oooooooo oooooooo
  ..------ -------- -----... .#oooo-o o-oooo#. oo#ooo#o #ooooo-o
  ........ ........ ........ #oo-oooo oooo-oo# oooooooo oooo#ooo

  %        T        t        *        ~        w        o        +
  ooo####o ...####. ...oo... ........ ........ oooooooo oooooooo -o-oo-oo
  oo#---#o .##-oo## ...oo... ...##... ..--.... oo--oooo o####ooo o-oo-oo-
  o#-..-o# #-o--oo# ...oo... ..#-o#.. -----.-- --oo--oo ##--##oo oooooooo
  #--.-oo# #oo-oo## ...oo... ..#o-#.. ooo--o-- oooooooo #-oo-##o ooo-oooo
  #--ooo## ##oo#-o# ...oo... ...##... oooooooo ooooo--o #o-oooo# o-oooo-o
  #ooooo## .#o##oo# ...oo... ....#.#. oooooooo o--oo-oo ##oooo## oooooooo
  o######o ..##oo#. ..ooo#.. .#..##.. oooooooo o-oo--oo o######o oooo-ooo
  oooooooo ...oo... .oo.o.#. ..###... oooooooo oooooooo oooooooo o-oooooo
END

LAND_TILES = {' ' => ['........'] * 8}
DRAWN_TILES.split("\n\n").each do |band|
  signs, *rows = band.lines.map(&:split)
  signs.each_with_index { |sign, i| LAND_TILES[sign] = rows.map { |row| row[i] } }
end

LAND = <<~'END'.lines.map { |line| line.chomp.ljust(32)[0, 32] }

     ([[)              ([)
    ([[[[)         ([[[[[[)
                                (
  [)         ([)
                    ()        ([)
              /\      ([[)
             /++\
            /++++\         /\
       T   /++++++\   T   /++\  T
       t  /++++++++\  t  /++++\ t
  ===  ============================
  ###*=######%########### *  #####
  ######%#######o######========%##
  ##%########%#########ooo########
  ########o##########%############
  ~~~~~~####~~~~~~~~~~~~####~~~~~~
  wwwwwwwoowwwwwwwwwwwwwwoowwwwwww
END
LAND.push('w' * 32) while LAND.length < 32

# The numbers of the tiles, in the order of their signs, and the memory:
# tiles at the beginning, the map at 1800
def land_memory
  signs = LAND_TILES.keys
  tiles = LAND_TILES.values.flat_map { |rows| tile_bytes(rows) }
  map = LAND.flat_map { |row| row.chars.map { |sign| signs.index(sign) } }
  tiles + [0] * (0x1800 - tiles.length) + map
end

if $PROGRAM_NAME == __FILE__
  puts "#{LAND_TILES.length} tiles, #{16 * LAND_TILES.length} bytes"
  LAND.each { |row| raise row unless row.length == 32 && row.chars.all? { |s| LAND_TILES[s] } }
  puts LAND.first(18).map { |row| row[0, 20] }
end
