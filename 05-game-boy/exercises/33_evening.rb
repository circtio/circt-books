require_relative '../labs/33_scene'

# The same landscape in the evening. Only 24 numbers have changed.
EVENING = [
  rgb(31, 18, 8), rgb(29, 12, 10), rgb(31, 28, 12), rgb(8, 3, 10),   # sky
  rgb(31, 18, 8), rgb(16, 9, 10), rgb(9, 4, 9), rgb(4, 1, 5),        # hill
  rgb(17, 9, 9), rgb(12, 6, 8), rgb(8, 3, 6), rgb(3, 1, 3),          # ground
  rgb(31, 22, 12), rgb(22, 10, 14), rgb(12, 5, 13), rgb(3, 1, 6)     # water
].freeze
old = (SKY + HILL).join(',')
text = PAINT.sub(old, EVENING.first(8).join(',')).sub((GROUND + WATER).join(','), EVENING.last(8).join(','))
raise 'nothing changed' if text == PAINT
video = land_memory
styles = [0] * 0x1800 + LAND.flat_map { |row| row.chars.map { |sign| PALETTE_OF[sign] } }
desk = ColorPocket.new(Console, {
  boy__boot__bytes: quick_boot, cart__rom: asm(text),
  boy__video__bytes: video, boy__video_two__bytes: styles
}, {keys: 0})
desk.pictures(3)
desk.save('ex33_evening')
