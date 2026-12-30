# The part of our ROM that looks after the screen. Programs may call
# HOME, SCROLL and COUT, at the addresses where the Apple II has them.
SCREEN_ROM = <<~'END'
  CH = $24                 ; where the cursor is: which column
  CV = $25                 ; and which line
  BASE = $28               ; the address of that line
  UPPER = $2A              ; the address of the line above it
  KEEPY = $35
  OUT = $36                ; the address of the program that prints

          .ORG $F800
  LINE_LO: .BYTE $00,$80,$00,$80,$00,$80,$00,$80
          .BYTE $28,$A8,$28,$A8,$28,$A8,$28,$A8
          .BYTE $50,$D0,$50,$D0,$50,$D0,$50,$D0
  LINE_HI: .BYTE 4,4,5,5,6,6,7,7
          .BYTE 4,4,5,5,6,6,7,7
          .BYTE 4,4,5,5,6,6,7,7

          .ORG $FBC1
  FIND:   TAY              ; put the address of line A into BASE
          LDA LINE_LO,Y
          STA BASE
          LDA LINE_HI,Y
          STA BASE+1
          RTS

  SCREEN: STY KEEPY        ; print the letter in A
          PHA
          CMP #$8D
          BEQ RETURN
          CMP #$88
          BEQ LEFT
          LDY CH
          STA (BASE),Y
          INC CH
          LDA CH
          CMP #40
          BCC DONE
  RETURN: LDA #0
          STA CH
          INC CV
          LDA CV
          CMP #24
          BCC MOVED
          DEC CV
          JSR SCROLL
  MOVED:  LDA CV
          JSR FIND
  DONE:   PLA
          LDY KEEPY
          RTS
  LEFT:   LDA CH           ; one place back
          BEQ DONE
          DEC CH
          JMP DONE

          .ORG $FC58
  HOME:   LDA #23          ; clear the lines from 23 up to 0
          STA CV
  WIPE:   LDA CV
          JSR FIND
          JSR CLEAR
          DEC CV
          BPL WIPE
          INC CV
          LDA #0
          STA CH
          JMP FIND

  CLEAR:  LDY #39          ; fill the line at BASE with spaces
          LDA #$A0
  SPACE:  STA (BASE),Y
          DEY
          BPL SPACE
          RTS

  SCROLL: TXA
          PHA
          LDX #0
          TXA
          JSR FIND
  UP:     LDA BASE         ; the line we were on becomes the upper one
          STA UPPER
          LDA BASE+1
          STA UPPER+1
          INX
          TXA
          JSR FIND
          LDY #39
  COPY:   LDA (BASE),Y
          STA (UPPER),Y
          DEY
          BPL COPY
          CPX #23
          BNE UP
          JSR CLEAR
          PLA
          TAX
          RTS

          .ORG $FDED
  COUT:   JMP (OUT)
  COUT1:  JMP SCREEN
END
