require_relative '../labs/12_board'
require_relative '../labs/13_monitor_rom'
require_relative '../labs/12_typing'
require_relative '../labs/03_change'

# A few small letters, five dots wide and seven high like the others.
# A real font needs all 26, and the ones with tails need the eighth row.
SMALL = {
  'e' => %w[..... ..... .###. #...# ##### #.... .###.],
  'l' => %w[.##.. ..#.. ..#.. ..#.. ..#.. ..#.. .###.],
  'o' => %w[..... ..... .###. #...# #...# #...# .###.]
}
BIG_FONT = FONT + Array.new(256, 0)
SMALL.each do |letter, rows|
  rows.each_with_index do |row, y|
    dots = row.chars.each_with_index.sum { |dot, i| dot == '#' ? 2 << i : 0 }
    BIG_FONT[(64 + letter.ord - 96) * 8 + y] = dots
  end
end

# Codes from E0 on are drawings 64 to 95. Below that nothing changes.
change('12_screen.rb', 'Screen', 'SmallLetters', {
  'depth: 512, width: 8, initial: FONT' => 'depth: 768, width: 8, initial: BIG_FONT',
  'wire :glyph_at, width: 9' => 'wire :glyph_at, width: 10',
  'glyph_at <= cat(byte[5..0], line[2..0])' => <<~'END'.chomp
    small = byte[7] & byte[6] & byte[5]
    glyph_at <= cat(small, byte[5] & ~small, byte[4..0], line[2..0])
  END
})
change('12_board.rb', 'AppleII', 'WithSmall',
       {'instance :screen, Screen' => 'instance :screen, SmallLetters'})
desk = Desk.new(WithSmall, {rom__bytes: rom_of(BIG_ROM)}, KEYS_UP)
desk.pictures(3)
desk.type("400:C8 E5 EC EC EF\r")
desk.pictures(1)
puts desk.rows.first(8).map { |row| row.first(70).each_slice(2).map { |a, _| '.#'[a] }.join }
