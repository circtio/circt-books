require_relative '14_board'
require_relative '09_asm'

HELLO = <<~END
  one  = 2
  page = 14
  slot = 15
  from = 13
  to   = 0x10
  high = 0x11
  keep = 0x12

          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI words
          STA from
          LDI 0
          STA to
          LDI 8
          STA high
  again:  LDI 0            ; fetch a letter from page 0
          STA page
          LDA from
          STA slot
          LDA (page, slot)
          JZ done
          STA keep
          LDA high         ; put it on the screen
          STA page
          LDA to
          STA slot
          LDA keep
          STA (page, slot)
          LDA from
          ADD one
          STA from
          LDA to
          ADD one
          STA to
          JMP again
  done:   HLT
  words:  BYTES 'H' 'E' 'L' 'L' 'O' 0
END

if $PROGRAM_NAME == __FILE__
  board = Board.new
  board.install(assemble(HELLO))
  rows, cycles = play(board)
  puts rows[0].strip, "#{cycles} cycles"
  raise 'wrong' unless rows[0].strip == 'HELLO'
end
