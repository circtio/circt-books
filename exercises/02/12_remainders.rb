require_relative 'change'

THREE = <<~END
  number = 10
  into   = 11
  answer = 12
          JMP start
          AT 0x20
  start:  LDI 7
          STA into
          LDI 200
          CALL remain
          STA 0x10
          LDI 100
          CALL remain
          STA 0x11
          LDI 50
          CALL remain
          STA 0x12
          HLT
  ; Give it a number in A. It gives back the remainder in A.
  remain: STA number
          DIV into
          MUL into
          STA answer
          LDA number
          SUB answer
          RET
END

memory = fill(0 => assemble(THREE))
match(CPU.new, memory)
raise 'wrong' unless memory[0x10, 3] == [200 % 7, 100 % 7, 50 % 7]
puts 'ok'
