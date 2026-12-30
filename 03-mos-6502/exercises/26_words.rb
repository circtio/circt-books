require_relative '../labs/26_nest'

MORE = <<~'END'
  SWAP:   .WORD *+2
          LDA 0,X
          LDY 1,X
          STA 1,X
          STY 0,X
          JMP NEXT

  DROP:   .WORD *+2
          INX
          JMP NEXT

  UNTIL:  .WORD *+2        ; take the top one; if it's 0, go back
          INX
          LDA $FF,X        ; where the top one was
          BEQ AGAIN
          JSR ALONG        ; not 0: go past the address
          JMP NEXT
  AGAIN:  LDY #1
          LDA (IP),Y
          PHA
          DEY
          LDA (IP),Y
          STA IP
          PLA
          STA IP+1
          JMP NEXT

  LESS:   .WORD ENTER, NUM, 255, PLUS, EXIT
  ZERO:   .WORD *+2        ; 1 if the top one is 0, or else 0
          LDY #0
          LDA 0,X
          BNE NOT
          INY
  NOT:    STY 0,X
          JMP NEXT

  MAIN:   .WORD NUM, 5
  LOOP:   .WORD DUP, SHOW, LESS, DUP, ZERO, UNTIL, LOOP, DROP
          .WORD NUM, 1, NUM, 2, SWAP, SHOW, SHOW, HALT
END

program = NEST.sub(/^ *MAIN:.*\n/) { MORE }
shown = []
with_simulator(CPU6502) do |s|
  bench = Bench.new(s, fill(assemble(program)), irq_n: 1, nmi_n: 1)
  finish_on(bench)
  shown = bench.log.select { |what, address,| what == 'W' && address == 0xd000 }.map { |row| row[2] }
end
puts shown.join(' ')
raise 'wrong' if shown != [5, 4, 3, 2, 1, 1, 2]
