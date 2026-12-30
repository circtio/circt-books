require_relative '16_board'
require_relative '16_tint'
require_relative '12_typing'

# Turn on the dots and do nothing more
LOOK = <<~'END'
          .ORG $D000
  START:  LDA $C050
          LDA $C057
  STOP:   JMP STOP
          .ORG $FFFC
          .WORD START
END

# Which box holds the first seven dots of row y?
def dots_at(y)
  0x2000 + y % 8 * 1024 + y / 8 % 8 * 128 + y / 64 * 40
end

BANDS = [[0x55, 0x2a], [0x2a, 0x55], [0xd5, 0xaa], [0xaa, 0xd5],
         [0x7f, 0x7f], [0xff, 0xff], [0x33, 0x66], [0x01, 0x00]]

if $PROGRAM_NAME == __FILE__
  memory = Array.new(0xc000, 0)
  192.times { |y| memory[dots_at(y), 40] = BANDS[y / 24] * 20 }
  desk = Desk.new(AppleII, {rom__bytes: rom_of(LOOK), ram__bytes: memory},
                  KEYS_UP)
  desk.pictures(3)
  desk.save('16_colors')
  BANDS.each_with_index do |pair, i|
    row = desk.rows[i * 24 + 4]
    red, green, blue = desk.paint(row)[3 * 280, 3]
    puts format('%02X %02X  %s  %3d %3d %3d', *pair, row[28, 28].join,
                red, green, blue)
  end
end
