require_relative '14_board'
require_relative '09_asm'

def verdict(first, second)
  assemble(<<~END)
    data  = 12
    sum   = 13
    page  = 14
    slot  = 15

            JMP start
            AT 0x20
    start:  LDI 0x0b         ; row 10, column 10
            STA page
            LDI 0x2a
            STA slot
            LDI #{first}
            STA data
            LDI #{second}
            ADD data
            STA sum
            JZ good
            LDI 'N'
            JMP print
    good:   LDI 'Y'
    print:  STA (page, slot)
            HLT
  END
end

if $PROGRAM_NAME == __FILE__
  [[0xfd, 0x03, 'Y'], [0xfd, 0x02, 'N'], [0, 0, 'Y']].each do |a, b, want|
    board = Board.new
    board.install(verdict(a, b))
    rows, cycles = play(board)
    puts format('%02X + %02X: sum %02X, "%s" at row 10, %d cycles',
                a, b, board.box(13), rows[10][10], cycles)
    raise 'wrong letter' unless rows[10][10] == want
    raise 'something else' unless rows.join.count(' ') == 1919
  end
end
