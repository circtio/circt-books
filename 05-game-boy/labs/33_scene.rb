require_relative '33_board'
require_relative '33_panel'
require_relative '07_letters'
require_relative '17_boot_rom'
require_relative '22_figures'

def rgb(red, green, blue) = red + 32 * green + 1024 * blue

SKY = [rgb(14, 22, 31), rgb(24, 28, 31), rgb(31, 31, 31), rgb(6, 12, 20)]
HILL = [rgb(14, 22, 31), rgb(16, 24, 8), rgb(8, 17, 5), rgb(3, 8, 3)]
GROUND = [rgb(28, 22, 12), rgb(22, 15, 7), rgb(15, 9, 4), rgb(6, 3, 2)]
WATER = [rgb(20, 27, 31), rgb(8, 18, 29), rgb(3, 10, 24), rgb(1, 4, 14)]
BAT_COLORS = [0, rgb(31, 24, 20), rgb(12, 6, 16), rgb(3, 1, 5)]
APPLE_COLORS = [0, rgb(31, 26, 22), rgb(27, 4, 4), rgb(10, 0, 2)]

# One color palette for each sign of the landscape
PALETTE_OF = {'/' => 1, '\\' => 1, '+' => 1, 'T' => 1, 't' => 1, '=' => 1, '*' => 1,
              '#' => 2, '%' => 2, 'o' => 2, 'w' => 2, '~' => 3}
PALETTE_OF.default = 0

PAINT = <<~END
          .ORG $100
          LD HL,COLORS
          LD A,$80         ; from box 0 on, one after the other
          LDH ($68),A
          LD B,32
  BACK:   LD A,(HL+)
          LDH ($69),A
          DEC B
          JR NZ,BACK
          LD A,$80
          LDH ($6A),A
          LD B,16
  FRONT:  LD A,(HL+)
          LDH ($6B),A
          DEC B
          JR NZ,FRONT
          LD A,$97
          LDH ($40),A
  STOP:   JR STOP
  COLORS: .WORD #{(SKY + HILL).join(',')}
          .WORD #{(GROUND + WATER).join(',')}
          .WORD #{(BAT_COLORS + APPLE_COLORS).join(',')}
END

def bat(x, y, frame, looks = 0)
  [[x, y, 0x70 + 2 * frame, looks], [x + 8, y, 0x70 + 2 * frame, looks + 0x20]]
end

if $PROGRAM_NAME == __FILE__
  video = land_memory
  video[0x700, 80] = figure_tiles
  styles = [0] * 0x1800 + LAND.flat_map { |row| row.chars.map { |sign| PALETTE_OF[sign] } }
  objects = bat(40, 26, 0) + bat(84, 40, 1) + bat(120, 60, 0, 0x80) + [[20, 80, 0x74, 1], [70, 78, 0x74, 1]]
  bytes = objects.flat_map { |x, y, tile, looks| [y + 16, x + 8, tile, looks] }
  bytes += [0] * (160 - bytes.length)
  desk = ColorPocket.new(Console, {
    boy__boot__bytes: quick_boot, cart__rom: asm(PAINT),
    boy__video__bytes: video, boy__video_two__bytes: styles,
    boy__oam_even__bytes: bytes.each_slice(2).map(&:first),
    boy__oam_odd__bytes: bytes.each_slice(2).map(&:last)
  }, {keys: 0})
  desk.pictures(3)
  desk.save('33_color')
end
