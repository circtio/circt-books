require_relative '17_word'
require_relative '20_cpu'

# Now every word begins with the address of the instructions that
# carry it out, so that a word can also be made of other words.
NEST = <<~'END'
  IP = $20                 ; where we are in the list
  W = $23                  ; the word we're doing, after a 6C
          .ORG $0200
  START:  LDX #$F0         ; an empty stack in page zero
          LDA #$6C         ; the code for JMP ( )
          STA W-1
          LDA #<MAIN
          STA IP
          LDA #>MAIN
          STA IP+1

  NEXT:   LDY #0           ; W is the next address in the list
          LDA (IP),Y
          STA W
          INY
          LDA (IP),Y
          STA W+1
          JSR ALONG
          JMP W-1          ; do the JMP ( ) that we've made there

  ALONG:  CLC              ; move IP to the next address
          LDA IP
          ADC #2
          STA IP
          BCC FINE
          INC IP+1
  FINE:   RTS

  ENTER:  LDA IP+1         ; a word made of words: save our place
          PHA
          LDA IP
          PHA
          CLC              ; and go on at W+2
          LDA W
          ADC #2
          STA IP
          LDA W+1
          ADC #0
          STA IP+1
          JMP NEXT

  EXIT:   .WORD *+2        ; the end of such a word
          PLA
          STA IP
          PLA
          STA IP+1
          JMP NEXT

  NUM:    .WORD *+2        ; put the next number in the list on the stack
          DEX
          LDY #0
          LDA (IP),Y
          STA 0,X
          JSR ALONG
          JMP NEXT

  DUP:    .WORD *+2        ; put another copy of the top one on
          LDA 0,X
          DEX
          STA 0,X
          JMP NEXT

  PLUS:   .WORD *+2        ; add the top two
          CLC
          LDA 1,X
          ADC 0,X
          INX
          STA 0,X
          JMP NEXT

  TIMES:  .WORD *+2        ; multiply the top two
          LDA #0
          LDY 0,X
  TIMES1: CLC
          ADC 1,X
          DEY
          BNE TIMES1
          INX
          STA 0,X
          JMP NEXT

  SHOW:   .WORD *+2        ; take the top one off and show it
          LDA 0,X
          INX
          STA $D000
          JMP NEXT

  HALT:   .WORD *+2
  STOP:   JMP STOP

  SQUARE: .WORD ENTER, DUP, TIMES, EXIT
  SUMSQ:  .WORD ENTER, SQUARE, NUM, 6, SQUARE, PLUS, EXIT
  MAIN:   .WORD NUM, 8, SUMSQ, SHOW, HALT
          .ORG $FFFC
          .WORD START
END

if $PROGRAM_NAME == __FILE__
  with_simulator(CPU6502) do |s|
    memory = fill(assemble(NEST))
    cycles = finish_on(Bench.new(s, memory, irq_n: 1, nmi_n: 1))
    puts "8 x 8 + 6 x 6 = #{memory[0xd000]}, in #{cycles} cycles"
    raise 'wrong' if memory[0xd000] != 100
  end
end
