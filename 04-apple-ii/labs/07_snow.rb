require_relative '07_board'
require_relative '05_letters'
require_relative '03_change'

# The same board, but the processor's turn begins too early
change('07_board.rb', 'AppleII', 'EarlyApple',
       {'(tick >= 7)' => '(tick >= 3)'})

BUSY = <<~'END'
          .ORG $0300
  START:  LDX $80          ; work a little in page zero
          INX
          STX $80
          LDA $2000,X
          STA $2100,X
          JMP START
          .ORG $FFFC
          .WORD START
END

page = page_of(['THE PROCESSOR IS BUSY, BUT WE DON\'T SEE IT'[0, 40]] * 24)
[AppleII, EarlyApple].each do |type|
  memory = fill(assemble(BUSY))
  memory[0x0400, 1024] = page
  desk = Desk.new(type, {ram__bytes: memory})
  desk.pictures(3)
  puts type.name, desk.letters.first(3)
  desk.save("07_#{type == AppleII ? 'good' : 'snow'}")
end
