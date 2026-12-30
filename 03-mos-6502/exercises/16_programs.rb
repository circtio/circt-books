require_relative 'on_model'

model, cycles = on_model(<<~'END', {}, a: 1, x: 2)
          .ORG $0200
          PHA
          TXA
          TSX
          LDY $0101,X      ; what was in A
          STA $0101,X
          TYA
          TAX              ; X has it now
          PLA
  STOP:   JMP STOP
END
raise 'exchange' if [model.a, model.x] != [2, 1]
puts "exchanged in #{cycles - 3} cycles"

list = (1..100).to_a
model, = on_model(<<~'END', 0x0320 => list)
          .ORG $0200
          LDX #0
  PUSH:   LDA $0320,X
          PHA
          INX
          CPX #100
          BNE PUSH
          LDX #0
  PULL:   PLA
          STA $0320,X
          INX
          CPX #100
          BNE PULL
  STOP:   JMP STOP
END
raise 'reverse' if model.memory[0x0320, 100] != list.reverse
puts 'turned round'

model, = on_model(<<~'END')
          .ORG $0200
          SED
          PHP
          PLA
          AND #$08
          BEQ NO
          LDA #1
  NO:     STA $40
  STOP:   JMP STOP
END
puts "D is #{model.memory[0x40]}"
