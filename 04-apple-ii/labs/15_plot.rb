require_relative '15_board'
require_relative '13_monitor_rom'
require_relative '12_typing'

# Draw one dot: X says how far to the right, and A how far down.
PLOT_ROM = <<~'END'
  DOTS = $26               ; the address of the row of dots
          .ORG $F940
  PLOT:   PHA
          LSR A
          LSR A
          LSR A
          JSR FIND         ; where would a letter be, eight times higher?
          LDA BASE
          STA DOTS
          PLA
          AND #7           ; go on by 1024 boxes for each row
          ASL A
          ASL A
          ADC BASE+1
          ADC #$1C
          STA DOTS+1
          TXA              ; seven dots to a byte
          LDY #$FF
          SEC
  SEVEN:  INY
          SBC #7
          BCS SEVEN
          ADC #7
          STX KEEPX
          TAX
          LDA (DOTS),Y
          ORA BITS,X
          STA (DOTS),Y
          LDX KEEPX
          RTS
  BITS:   .BYTE 1, 2, 4, 8, 16, 32, 64
  KEEPX = $30
END

# Make a picture of dots with four lines of text under it.
CURVE = <<~'END'
  FROM = $12
          .ORG $D000
  MAIN:   LDA #$20         ; clear the boxes from 2000 to 3FFF
          STA FROM+1
          LDY #0
          STY FROM
          TYA
  WIPES:  STA (FROM),Y
          INY
          BNE WIPES
          INC FROM+1
          LDX FROM+1
          CPX #$40
          BNE WIPES
          LDA #22
          STA CV
          JSR FIND
          LDX #0
  WRITE:  LDA WORDS,X
          BEQ DRAW
          ORA #$80
          JSR COUT
          INX
          BNE WRITE
  DRAW:   LDA $C050        ; a picture,
          LDA $C053        ; with text,
          LDA $C057        ; in dots
          LDX #0
  CURVE:  LDA HEIGHTS,X
          JSR PLOT
          LDA #80          ; and a line across the middle
          JSR PLOT
          INX
          BNE CURVE
  STOP:   JMP STOP
  WORDS:  .BYTE "FIVE HUNDRED AND TWELVE DOTS", 0
          .ORG $D100
  HEIGHTS: .BYTE NUMBERS
END

def curve_rom
  heights = 256.times.map do |x|
    (80 - 75 * Math.sin(x / 20.0) * (1 - x / 300.0)).round
  end
  rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + PLOT_ROM +
         CURVE.sub('NUMBERS', heights.join(', ')))
end

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {rom__bytes: curve_rom}, KEYS_UP)
  desk.pictures(30)
  desk.save('15_plot')
  dots = desk.rows.first(160).sum { |row| row.sum } / 2
  puts "#{dots} dots are light"
end
