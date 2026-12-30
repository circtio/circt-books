require_relative '17_word'
require_relative '20_cpu'

# A program that is a list of addresses, and the little loop that
# follows it.
WORDS = <<~'END'
  IP = $20                 ; where we are in the list
  HOLD = $22               ; the address we've just read
          .ORG $0200
  START:  LDX #$F0         ; an empty stack in page zero
          LDA #<LIST
          STA IP
          LDA #>LIST
          STA IP+1
          JMP NEXT

  LIST:   .WORD NUM,6,NUM,7,TIMES,NUM,58,PLUS,SHOW,HALT

  NEXT:   LDY #0           ; read the next address in the list
          LDA (IP),Y
          STA HOLD
          INY
          LDA (IP),Y
          STA HOLD+1
          CLC
          LDA IP
          ADC #2
          STA IP
          BCC GO
          INC IP+1
  GO:     JMP (HOLD)

  NUM:    DEX              ; put the next thing in the list on the stack
          LDY #0
          LDA (IP),Y
          STA 0,X
          CLC
          LDA IP
          ADC #2
          STA IP
          BCC NUM1
          INC IP+1
  NUM1:   JMP NEXT

  PLUS:   CLC              ; add the top two
          LDA 1,X
          ADC 0,X
          INX
          STA 0,X
          JMP NEXT

  TIMES:  LDA #0           ; multiply the top two
          LDY 0,X
  TIMES1: CLC
          ADC 1,X
          DEY
          BNE TIMES1
          INX
          STA 0,X
          JMP NEXT

  SHOW:   LDA 0,X          ; take the top one off and show it
          INX
          STA $D000
          JMP NEXT

  HALT:   JMP HALT
          .ORG $FFFC
          .WORD START
END

if $PROGRAM_NAME == __FILE__
  with_simulator(CPU6502) do |s|
    memory = fill(assemble(WORDS))
    cycles = finish_on(Bench.new(s, memory, irq_n: 1, nmi_n: 1))
    puts "6 7 TIMES 58 PLUS SHOW gives #{memory[0xd000]}, in #{cycles} cycles"
    raise 'wrong' if memory[0xd000] != 100
  end
end
