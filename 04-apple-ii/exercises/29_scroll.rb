require_relative '../labs/14_board'
require_relative '../labs/13_monitor_rom'
require_relative '../labs/12_typing'
require_relative '../labs/05_letters'
require_relative '../labs/03_change'

# TOP says which line of the text page is at the top of the screen. A
# program writes it to C07F.
change('14_screen.rb', 'Screen', 'Rolling', {
  "  input :flash\n" => "  input :flash\n  input :top, width: 5\n",
  "    rows = cat(line[5..3], lit(0, width: 7))\n" => <<~'END',
    sum = cat(lit(0, width: 1), line[7..3]) + cat(lit(0, width: 1), top)
    row = mux(sum[5..0] >= 24, sum[5..0] - 24, sum[5..0])
    rows = cat(row[2..0], lit(0, width: 7))
  END
  'line[7..6], line[7..6]' => 'row[4..3], row[4..3]'
})
change('14_board.rb', 'AppleII', 'RollingApple', {
  'instance :screen, Screen' => "wire :top, width: 5\n  instance :screen, Rolling\n  port :top => [:screen, :top]",
  'reset_values: {fields: 0} do' => "reset_values: {fields: 0, top: 0} do\n" \
    "    top <= mux(last & ~rw & (addr == 0xc07f), from_cpu[4..0], top)"
})

# The cursor stays on line 23 of the screen, which is line TOP + 23 of the
# page, or TOP - 1.
rolling = SCREEN_ROM.sub(/^ *SCROLL: TXA.*?RTS\n/m, <<~'END')
  SCROLL: LDA TOPLINE      ; the top line becomes the bottom one
          JSR FINDIT
          JSR CLEAR
          INC TOPLINE
          LDA TOPLINE
          CMP #24
          BCC NOTYET
          LDA #0
          STA TOPLINE
  NOTYET: STA $C07F
          RTS
  FINDIT: TAY
          LDA LINE_LO,Y
          STA BASE
          LDA LINE_HI,Y
          STA BASE+1
          RTS
END
rolling = rolling.sub(/^ *FIND:   TAY.*\n/, "FIND:   CLC\n        JMP FIND2\n") + <<~'END'
  TOPLINE = $23
          .ORG $F700
  FIND2:  ADC TOPLINE
          CMP #24
          BCC FITS
          SBC #24
  FITS:   JMP FINDIT
END
# FIND got shorter, so what's left of it has to go.
rolling = rolling.sub(/JMP FIND2\n.*?RTS\n/m, "JMP FIND2\n")

PRINTING = <<~'END'
          .ORG $D000
  MAIN:   LDX #0
  LINE1:  STX $50
          TXA
          JSR PRBYTE
          JSR CROUT
          LDX $50
          INX
          CPX #100
          BNE LINE1
  STOP:   JMP STOP
END
reset = RESET_ROM.sub(/^ *BIT TAKEN\n/, "        LDA #0\n        STA TOPLINE\n        STA $C07F\n")
names = {}
rom = rom_of(rolling + KEYS_ROM + reset + MONITOR.sub('MAIN:', 'MON0:') + PRINTING, names)
desk = Desk.new(RollingApple, {rom__bytes: rom}, KEYS_UP)
desk.run(14) until desk.look(:cpu__pc_out) == names['SCROLL'] + 1
cycles = 0
until desk.look(:cpu__pc_out) == names['MOVED']
  desk.run(14)
  cycles += 1
end
desk.pictures(20)
puts "one scroll: #{cycles} cycles", desk.letters.join(' ')
