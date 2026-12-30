require_relative '16_board'
require_relative '16_tint'
require_relative '13_monitor_rom'
require_relative '12_typing'

# All sixteen colors, two columns for each, and their numbers below
BLOCKS = <<~'END'
          .ORG $D000
  MAIN:   LDA $C050
          LDA $C053
          LDA $C056
          LDX #19
  LINES:  TXA
          JSR FIND
          LDY #35
  BARS:   TYA
          SEC
          SBC #4
          LSR A
          STA $10          ; the color goes into both halves
          ASL A
          ASL A
          ASL A
          ASL A
          ORA $10
          STA (BASE),Y
          DEY
          CPY #4
          BCS BARS
          DEX
          BPL LINES
          LDA #21
          JSR FIND
          LDY #35
  DIGITS: TYA
          SEC
          SBC #4
          LSR A
          ORA #$B0
          CMP #$BA
          BCC WRITE
          ADC #6
  WRITE:  STA (BASE),Y
          DEY
          DEY
          CPY #4
          BCS DIGITS
  STOP:   JMP STOP
END

if $PROGRAM_NAME == __FILE__
  rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + BLOCKS)
  desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  desk.pictures(6)
  desk.save('17_blocks')
  colors = desk.paint(desk.rows[80]).each_slice(3).to_a
  16.times do |color|
    x = (4 + 2 * color) * 14 + 14
    puts format('%X  %3d %3d %3d', color, *colors[x])
  end
end
