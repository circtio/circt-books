require_relative '../../labs/02/15_shared'
require_relative 'change'

TWO = <<~END
  total = 3
  part  = 4
          JMP start
          AT 0x20
  start:  LDI 0
          STA total
          LDI 3
          CALL ask
          LDI 4
          CALL ask
          HLT
  ; A holds the page. Each list has 10 bytes, from the start of its page.
  ask:    STA (io, page)
          LDI 0
          STA (io, base)
          LDI 10
          STA (io, count)
          STA (io, go)
  wait:   LDA (io, go)
          JNZ wait
          LDA (io, sum)
          STA part
          LDA total
          ADD part
          STA total
          RET
  io:     BYTES 0x0f
  page:   BYTES 0x80
  base:   BYTES 0x81
  count:  BYTES 0x82
  go:     BYTES 0x83
  sum:    BYTES 0x84
END

first = [1] * 10
second = [2] * 10
board = SharedBoard.new
board.install(fill(0 => assemble(TWO), 0x0300 => first,
                   0x0400 => second).first(0x0500))
500.times do
  break if board.get_output(:halted) == 1

  edge(board)
end
raise 'wrong total' unless board.box(3) == 30
puts 'ok'
