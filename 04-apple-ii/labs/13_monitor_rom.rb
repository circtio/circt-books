require_relative '12_keys_rom'

# Looks into boxes, changes them, and starts programs
MONITOR = <<~'END'
  MODE = $31               ; what came before the number
  DIGITS = $34             ; how many digits it has
  FIRST = $3C
  LAST = $3E               ; the number that's being read
  STORE = $40              ; the box to be filled next

          .ORG $F840
  MAIN:
  MON:    LDA #$AA         ; a star
          STA PROMPT
          JSR GETLNZ
          LDY #0
          STY MODE
  NUMBER: LDA #0
          STA LAST
          STA LAST+1
          STA DIGITS
  DIGIT:  LDA LINE,Y
          INY
          EOR #$B0         ; B0 to B9 become 0 to 9
          CMP #10
          BCC GOOD
          ADC #$88         ; and C1 to C6 become FA to FF
          CMP #$FA
          BCC ENDING
  GOOD:   ASL A
          ASL A
          ASL A
          ASL A
          LDX #4           ; push four bits into LAST from the right
  PUSH:   ASL A
          ROL LAST
          ROL LAST+1
          DEX
          BNE PUSH
          INC DIGITS
          BNE DIGIT

  ENDING: LDA LINE-1,Y     ; what stands after the number?
          CMP #$C7         ; G
          BEQ GO
          CMP #$BA         ; :
          BEQ COLON
          CMP #$AE         ; .
          BEQ DOT
          LDA DIGITS       ; a space or the end, but was there a number?
          BEQ NEXT1
          LDX MODE
          BEQ ONE
          DEX
          BEQ MANY
          LDA LAST         ; it's a number to be stored
          LDX #0
          STA (STORE,X)
          INC STORE
          BNE NEXT1
          INC STORE+1
  NEXT1:  LDA LINE-1,Y
          CMP #$8D
          BNE NUMBER
          BEQ MON

  GO:     JSR JUMP
          JMP MON
  JUMP:   JMP (LAST)

  COLON:  LDA LAST
          STA STORE
          LDA LAST+1
          STA STORE+1
          LDA #2
          BNE SET
  DOT:    JSR BEGIN
          LDA #1
  SET:    STA MODE
          BNE NUMBER

  ONE:    JSR BEGIN
  MANY:   JSR SHOW
          LDA #0
          STA MODE
          BEQ NEXT1

  BEGIN:  LDA LAST
          STA FIRST
          LDA LAST+1
          STA FIRST+1
          RTS

  SHOW:   TYA              ; show the boxes from FIRST to LAST
          PHA
  ROW:    JSR CROUT
          LDA FIRST+1
          JSR PRBYTE
          LDA FIRST
          JSR PRBYTE
          LDA #$AD         ; -
          JSR COUT
  BOX:    LDA #$A0
          JSR COUT
          LDY #0
          LDA (FIRST),Y
          JSR PRBYTE
          LDA FIRST        ; is FIRST still smaller than LAST?
          CMP LAST
          LDA FIRST+1
          SBC LAST+1
          BCS SHOWN
          INC FIRST
          BNE SAME
          INC FIRST+1
  SAME:   LDA FIRST
          AND #7
          BNE BOX
          BEQ ROW          ; begin a new row at every multiple of 8
  SHOWN:  PLA
          TAY
          RTS

          .ORG $FDDA       ; this runs into COUT, which is at FDED
  PRBYTE: PHA              ; print A as two digits
          LSR A
          LSR A
          LSR A
          LSR A
          JSR PRHEX
          PLA
          AND #$0F
  PRHEX:  ORA #$B0
          CMP #$BA
          BCC COUT
          ADC #6           ; A comes seven places after 9
END

BIG_ROM = SCREEN_ROM + KEYS_ROM + RESET_ROM + MONITOR
