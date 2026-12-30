require_relative '12_board'
require_relative '12_keys_rom'
require_relative '12_typing'
require_relative '05_letters'

# Asks for a line, and says it again
ECHO = <<~'END'
          .ORG $D000
  MAIN:   LDA #$BE         ; >
          STA PROMPT
  AGAIN:  JSR GETLN
          LDX #0
  SAY:    LDA LINE,X
          JSR COUT
          INX
          CMP #$8D
          BNE SAY
          JMP AGAIN
END

if $PROGRAM_NAME == __FILE__
  rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + ECHO)
  desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  desk.pictures(3)
  desk.type("HELLO\r2 AMD\b\bND 2 ARE 4!\r")
  desk.type('AND NOW')
  desk.pictures(1)
  puts desk.letters.first(5)

  # The cursor is in column 8 of line 4.
  flashes = 40.times.map do
    desk.pictures(1)
    desk.rows[4 * 8][8 * 14]
  end
  puts "the cursor in 40 pictures: #{flashes.join}"
end
