require_relative '../../labs/02/14_board'
require_relative '../../labs/02/09_asm'

def printer(number)
  <<~END
  zero    = 3
    left    = 4
    by      = 5
    digit   = 6
    page    = 14
    slot    = 15
            JMP start
            AT 0x20
    start:  LDI '0'
            STA zero
            LDI 8
            STA page
            LDI #{number}
            STA left
            LDI 100
            STA by
            LDI 0
            STA slot
            CALL one_digit
            LDI 10
            STA by
            LDI 1
            STA slot
            CALL one_digit
            LDI 1
            STA by
            LDI 2
            STA slot
            CALL one_digit
            HLT
  one_digit:
            LDA left
            DIV by
            STA digit
            ADD zero
            STA (page, slot)
            LDA digit        ; take away what we've printed
            MUL by
            STA digit
            LDA left
            SUB digit
            STA left
            RET
  END
end

[0, 7, 42, 100, 255].each do |number|
  board = Board.new
  board.install(assemble(printer(number)))
  rows, = play(board)
  raise "#{number}: #{rows[0].strip}" unless rows[0].strip == format('%03d', number)
end
puts 'ok'
