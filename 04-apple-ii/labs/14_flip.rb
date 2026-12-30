require_relative '14_board'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '05_letters'

# A square of stars that moves. It's drawn on the page that PAGE says:
# 0 for the first and 4 for the second. FLIP is 4 if we use both.
SQUARE = <<~'END'
  PAGE = $10
  PLACE = $11
  FROM = $12
          .ORG $D000
  MAIN:   LDA #0
          STA PLACE
          STA PAGE
  AGAIN:  LDA PAGE
          EOR #FLIP        ; take the page that nobody's looking at
          STA PAGE
          CLC
          ADC #4
          STA FROM+1
          LDA #0
          STA FROM
          LDX #4
          TAY
          LDA #$A0
  WIPES:  STA (FROM),Y     ; wipe it
          INY
          BNE WIPES
          INC FROM+1
          DEX
          BNE WIPES
          LDX #8           ; the square covers lines 8 to 15
  LINES:  TXA
          JSR FIND
          LDA BASE+1
          ORA PAGE
          CLC
          ADC PAGE
          AND #$0F
          STA BASE+1
          LDA PLACE
          CLC
          ADC #7
          TAY
          LDA #$AA
  STARS:  STA (BASE),Y
          DEY
          CPY PLACE
          BPL STARS
          INX
          CPX #16
          BNE LINES
          LDY #0
          LDA PAGE
          BEQ FIRST1
          INY
  FIRST1: LDA $C054,Y      ; and now show this page
          INC PLACE
          LDA PLACE
          AND #$1F
          STA PLACE
          JMP AGAIN
END

if $PROGRAM_NAME == __FILE__
  desk = nil
  {'one page' => 0, 'two pages' => 4}.each do |name, flip|
    rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + SQUARE, {'FLIP' => flip})
    desk ? desk.switch_on({rom__bytes: rom}, KEYS_UP) :
           desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
    desk.pictures(4)
    bad = 0
    60.times do |i|
      desk.pictures(1)
      next if desk.letters.join.count('*') == 64

      bad += 1
      desk.save("14_#{name.tr(' ', '_')}") if bad == 5
    end
    puts "#{name}: #{bad} pictures out of 60 aren't right"
  end
end
