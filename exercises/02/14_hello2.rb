require_relative '../../labs/02/14_board'
require_relative '../../labs/02/09_asm'

HELLO = <<~END
  one     = 2
  from_pg = 10
  from_sl = 11
  to_pg   = 12
  to_sl   = 13
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA from_pg
          STA to_sl
          LDI words
          STA from_sl
          LDI 8
          STA to_pg
  again:  LDA (from_pg, from_sl)
          JZ done
          STA (to_pg, to_sl)
          LDA from_sl
          ADD one
          STA from_sl
          LDA to_sl
          ADD one
          STA to_sl
          JMP again
  done:   HLT
  words:  BYTES 'H' 'E' 'L' 'L' 'O' 0
END

board = Board.new
board.install(assemble(HELLO))
rows, cycles = play(board)
raise 'wrong' unless rows[0].strip == 'HELLO'
puts "#{cycles} cycles", 'ok'
