require_relative 'change'

ZEROS = <<~END
  one   = 2
  zeros = 3
  left  = 4
  page  = 14
  slot  = 15
          JMP start
          AT 0x20
  start:  LDI 1
          STA one
          LDI 0
          STA zeros
  again:  LDA left
          JZ done
          LDA (page, slot)
          JNZ move
          LDA zeros
          ADD one
          STA zeros
  move:   LDA slot
          ADD one
          STA slot
          JNZ same
          LDA page
          ADD one
          STA page
  same:   LDA left
          SUB one
          STA left
          JMP again
  done:   HLT
END

[[0, 5, 0, 0], [], [1, 2], [0]].each do |list|
  memory = fill(0 => assemble(ZEROS), 0x02fe => list,
                4 => [list.length], 14 => [0x02, 0xfe])
  match(CPU.new, memory)
  raise 'wrong count' unless memory[3] == list.count(0)
end
puts 'ok'
