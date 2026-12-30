require_relative '19_board'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '19_knob_rom'
require_relative '05_letters'

# Show both knobs and both buttons, for ever
SHOWING = <<~'END'
          .ORG $D000
  MAIN:   LDA #0
          STA CH
          STA CV
          JSR FIND
          LDX #0
          JSR PREAD
          TYA
          JSR PRBYTE
          LDA #$A0
          JSR COUT
          LDX #1
          JSR PREAD
          TYA
          JSR PRBYTE
          LDX #1
  BUTTON: LDA $C060,X
          ASL A
          LDA #$A0
          BCC UP1
          LDA #$AA
  UP1:    JSR COUT
          INX
          CPX #3
          BNE BUTTON
          BEQ MAIN
END

if $PROGRAM_NAME == __FILE__
  rom = rom_of(BIG_ROM + KNOB_ROM + SHOWING)
  desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  desk.pictures(4)
  [[0, 255], [1, 128], [50, 200], [200, 7], [255, 0]].each_with_index do |(a, b), i|
    desk.set(:knob0, a)
    desk.set(:knob1, b)
    desk.set(:button0, i[0])
    desk.set(:button1, i[1])
    desk.pictures(3)
    puts format('knobs at %02X and %02X, buttons %d %d:  %s', a, b, i[0], i[1],
                desk.letters[0])
  end
end
