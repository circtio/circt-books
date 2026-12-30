require_relative '../labs/15_plot'

def cycles_from(desk, from, to)
  desk.run(14) until desk.look(:cpu__pc_out) == from
  cycles = 0
  until desk.look(:cpu__pc_out) == to
    desk.run(14)
    cycles += 1
  end
  cycles
end

# A level line in row A, from column START to column FINISH
LEVEL = <<~'END'
  START = $10
  FINISH = $11
  MASK = $12
  LASTY = $13
          .ORG $FA00
  LEVEL:  LDX #0           ; the address of the row, as in PLOT
          JSR PLOT0
          LDA FINISH
          JSR DIVIDE
          STY LASTY
          LDA ENDS,X       ; everything up to this dot
          STA MASK
          LDA START
          JSR DIVIDE
          LDA STARTS,X     ; everything from this dot on
          CPY LASTY
          BEQ SHORT
  WHOLE:  ORA (DOTS),Y
          STA (DOTS),Y
          INY
          LDA #$7F
          CPY LASTY
          BNE WHOLE
  SHORT:  AND MASK
          ORA (DOTS),Y
          STA (DOTS),Y
          RTS
  DIVIDE: LDY #$FF
          SEC
  SEVEN1: INY
          SBC #7
          BCS SEVEN1
          ADC #7
          TAX
          RTS
  STARTS: .BYTE 127, 126, 124, 120, 112, 96, 64
  ENDS:   .BYTE 1, 3, 7, 15, 31, 63, 127
END

# PLOT's first half as a routine of its own
FIND_ROW = PLOT_ROM[/PLOT: .*?STA DOTS\+1\n/m].sub('PLOT: ', 'PLOT0:') + "  RTS\n"
CLEAN = CURVE[/ORG.*?BNE WIPES\n.*?BNE WIPES\n/m]

TWO_LINES = "  FROM = $12\n          .#{CLEAN}" + <<~'END' + "          .ORG $F9A0\n" + FIND_ROW
          LDA $C050
          LDA $C052
          LDA $C057
          LDA #10
          STA START
          LDA #249
          STA FINISH
          LDA #50
  ONCE:   JSR LEVEL
  TWICE:  LDX #10
  DOT1:   LDA #60
          JSR PLOT
          INX
          CPX #250
          BNE DOT1
          NOP              ; a 6502 reads this once in every round
  STOP:   JMP STOP
END
names = {}
rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + PLOT_ROM + LEVEL + TWO_LINES, names)
desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
fast = cycles_from(desk, names['ONCE'], names['TWICE'])
slow = cycles_from(desk, names['TWICE'], names['STOP'])
desk.pictures(2)
raise 'the lines differ' unless desk.rows[50] == desk.rows[60]

puts "240 dots: LEVEL #{fast} cycles, PLOT #{slow} (#{slow / 240} for a dot)"
puts "#{desk.rows[50].sum / 2} dots are light, from #{desk.rows[50].index(1) / 2}"

# Two tables with 256 boxes each instead of the division
tables = PLOT_ROM.sub(/^ *TXA  +; seven dots.*?ADC #7\n.*?TAX\n/m) do
  <<~'END'
          LDY SEVENTHS,X
          STX KEEPX
          LDA REST,X
          TAX
  END
end
raise if tables == PLOT_ROM

tables += "          .ORG $F500\n  SEVENTHS: .BYTE #{256.times.map { |x| x / 7 }.join(', ')}\n" \
          "          .ORG $F600\n  REST: .BYTE #{256.times.map { |x| x % 7 }.join(', ')}\n"
names = {}
rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + tables + LEVEL + TWO_LINES, names)
desk.switch_on({rom__bytes: rom}, KEYS_UP)
quick = cycles_from(desk, names['TWICE'], names['STOP'])
desk.pictures(2)
raise 'the lines differ' unless desk.rows[50] == desk.rows[60]

puts "with tables: #{quick / 240} cycles for a dot"
