require_relative '08_board'
require_relative '05_letters'

HELLO = <<~'END'
          .ORG $D000
  START:  LDX #0           ; fill the screen with spaces
          LDA #$A0
  CLEAR:  STA $0400,X
          STA $0500,X
          STA $0600,X
          STA $0700,X
          INX
          BNE CLEAR
  NEXT:   LDA TEXT,X       ; X is 0 again
          BEQ DONE
          ORA #$80
          STA $0400,X
          INX
          BNE NEXT
  DONE:   STA $D000        ; try to write into the ROM
          LDA $D000
          STA $0480
  STOP:   JMP STOP
  TEXT:   .BYTE "HELLO FROM D000", 0
          .ORG $FFFC
          .WORD START
END

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {rom__bytes: rom_of(HELLO)})
  desk.pictures(3)
  puts desk.letters.first(2)
  raise 'the ROM has changed' unless desk.letters[1].start_with?('"')
end
