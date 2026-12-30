require_relative '15_shared'
require_relative '09_asm'

ASK = <<~END
  total = 3

          JMP start
          AT 0x20
  start:  LDI 0x03          ; the list is in page 3,
          STA (io, page)
          LDI 0x00          ; starting in its box 0,
          STA (io, base)
          LDI 100           ; and it's 100 bytes long
          STA (io, count)
          STA (io, go)
  wait:   LDA (io, go)
          JNZ wait
          LDA (io, sum)
          STA total
          HLT

  io:     BYTES 0x0f
  page:   BYTES 0x80
  base:   BYTES 0x81
  count:  BYTES 0x82
  go:     BYTES 0x83
  sum:    BYTES 0x84
END

if $PROGRAM_NAME == __FILE__
  list = (1..100).to_a
  board = SharedBoard.new
  board.install(fill(0 => assemble(ASK), 0x0300 => list).first(0x0400))
  cycles = 0
  taken = []
  until board.get_output(:halted) == 1
    taken << cycles if board.get_output(:take) == 1
    edge(board)
    cycles += 1
  end
  puts "total #{board.box(3)}, #{cycles} cycles"
  puts "#{taken.length} bytes taken, in cycles #{taken.first} to #{taken.last}"
  puts "the first few: #{taken.first(12).join(' ')}"
  raise 'wrong total' unless board.box(3) == list.sum % 256
end
