require_relative '07_board'
require_relative '05_letters'

FILL = <<~'END'
  SHOWN = $10
          .ORG $0300
  START:  LDA #$A0
          STA SHOWN
  AGAIN:  LDX #0           ; fill all four pages of the screen
          LDA SHOWN
  NEXT:   STA $0400,X
          STA $0500,X
          STA $0600,X
          STA $0700,X
          INX
          BNE NEXT
          INC SHOWN
          BNE AGAIN
          BEQ START
          .ORG $FFFC
          .WORD START
END

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {ram__bytes: fill(assemble(FILL))})
  desk.pictures(3)
  4.times do
    desk.pictures(1)
    kinds = desk.letters.map { |line| line.chars.uniq.join }
    puts kinds.first(12).join(' ')
  end
  desk.save('07_share')
end
