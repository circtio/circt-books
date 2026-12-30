require_relative '09_screen_rom'

# The part of the ROM that looks after the keyboard
KEYS_ROM = <<~'END'
  PROMPT = $33             ; the letter that begins a line
  IN = $38                 ; the address of the program that gets keys
  LINE = $0200             ; where a line is put
  KEY = $C000
  TAKEN = $C010

          .ORG $FD0C
  RDKEY:  LDY CH           ; what's under the cursor?
          LDA (BASE),Y
          PHA
          AND #$3F
          ORA #$40         ; let it flash
          STA (BASE),Y
          PLA
          JMP (IN)
  KEYIN:  BIT KEY          ; wait until bit 7 is 1
          BPL KEYIN
          STA (BASE),Y     ; put back what was there
          LDA KEY
          BIT TAKEN
          RTS

          .ORG $FD67
  GETLNZ: JSR CROUT        ; first go to a new line
  GETLN:  LDA PROMPT
          JSR COUT
          LDX #0
  NEXT:   JSR RDKEY
          CMP #$88
          BEQ RUBOUT
          STA LINE,X
          JSR COUT
          INX
          BEQ GETLNZ       ; 256 letters are too many: begin again
          CMP #$8D
          BNE NEXT
          RTS
  RUBOUT: DEX
          BMI GETLN
          JSR COUT
          JMP NEXT
  CROUT:  LDA #$8D
          JMP COUT
END

# After a reset: set up the screen and the keyboard, and go on at MAIN.
RESET_ROM = <<~'END'
          .ORG $FA62
  RESET:  CLD
          LDX #$FF
          TXS
          LDA #<COUT1
          STA OUT
          LDA #>COUT1
          STA OUT+1
          LDA #<KEYIN
          STA IN
          LDA #>KEYIN
          STA IN+1
          BIT TAKEN
          JSR HOME
          JMP MAIN
          .ORG $FFFC
          .WORD RESET
END
