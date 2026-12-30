require_relative '03_sum'

CLOCK = <<~'END'
  LETTER = $D000
  TIMER = $D010
  MINUTES = $10
  SECONDS = $11
  CHANGED = $12
          .ORG $E000
  START:  LDX #$FF
          TXS
          CLD
          LDA #0
          STA CHANGED
          STA MINUTES
          LDA #$57         ; so that we needn't wait long
          STA SECONDS
          CLI
  WAIT:   LDA CHANGED      ; has the time changed?
          BEQ WAIT
          LDA #0
          STA CHANGED
          SEI              ; don't let it change between these two
          LDA MINUTES
          LDX SECONDS
          CLI
          JSR PAIR
          LDA #':'
          STA LETTER
          TXA
          JSR PAIR
          LDA #' '
          STA LETTER
          JMP WAIT

  PAIR:   PHA              ; print two digits
          LSR A
          LSR A
          LSR A
          LSR A
          JSR DIGIT
          PLA
          AND #$0F
  DIGIT:  ORA #$30
          STA LETTER
          RTS

  TICK:   PHA              ; the timer has asked for us
          STA TIMER        ; tell it that it's been heard
          SED
          CLC
          LDA SECONDS
          ADC #1
          STA SECONDS
          CMP #$60
          BNE DONE
          LDA #0
          STA SECONDS
          LDA MINUTES
          ADC #0           ; the CMP has left C at 1
          STA MINUTES
  DONE:   INC CHANGED
          PLA
  NONE:   RTI              ; nothing to do for an NMI
          .ORG $FFFA
          .WORD NONE, START, TICK
END
