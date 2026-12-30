require_relative 'on_model'
require_relative '../labs/25_sort'

INSERTION = <<~'END'
  LIST = $10
  NUMBER = $20
  PLACE = $21
          .ORG $0200
          LDX #1
  NEXT:   STX PLACE
          LDA LIST,X       ; the number that we're placing
          STA NUMBER
  MOVE:   LDA LIST-1,X
          CMP NUMBER
          BCC HERE
          BEQ HERE
          STA LIST,X       ; larger: move it up
          DEX
          BNE MOVE
  HERE:   LDA NUMBER
          STA LIST,X
          LDX PLACE
          INX
          CPX #5
          BNE NEXT
  STOP:   JMP STOP
END

# After each round there's one place less to look at.
SHORTER = <<~'END'
  LIST = $10
  LAST = $20
          .ORG $0200
          LDA #0
          STA LAST
  PASS:   LDY #0
          LDX #4
  PAIR:   LDA LIST-1,X
          CMP LIST,X
          BCC FINE
          BEQ FINE
          PHA
          LDA LIST,X
          STA LIST-1,X
          PLA
          STA LIST,X
          INY
  FINE:   DEX
          CPX LAST
          BNE PAIR
          INC LAST
          LDA LAST
          CMP #4           ; four rounds are always enough
          BEQ STOP
          TYA
          BNE PASS
  STOP:   JMP STOP
END

{'bubble' => SORT, 'insertion' => INSERTION, 'shorter rounds' => SHORTER}.each do |name, program|
  times = [5, 2, 8, 1, 9].permutation.map do |list|
    model, cycles = on_model(program, 0x10 => list)
    raise "#{name} #{list}" if model.memory[0x10, 5] != list.sort

    cycles
  end
  puts "#{name}: #{times.min} to #{times.max}, #{times.sum / times.length} on average"
end
