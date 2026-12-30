# Reads one sector: number SECTOR of the track that the head is on.
# WAITING is what's done after each byte before the next one is awaited.
READ_ROM = <<~'END'
  TO = $26                 ; where the bytes go
  SECTOR = $3D
  HOLD = $3C
  THIRD = $3E
  FIELD = $42              ; sector, track, volume from here on
  LOW = $0300              ; the 86 bytes with the low bits
  TABLE = $02D6            ; from a code to its number; begins at +$96

          .ORG $D100
  MAKE:   LDX #0           ; X counts the good codes
          LDY #$96         ; Y goes through the bytes
  TRY:    TYA
          STA HOLD
          ASL A
          AND HOLD
          ASL A            ; are there two ones side by side?
          BEQ BAD
          TYA
          EOR #$FF
          STA HOLD
          ASL A
          AND HOLD         ; a one for every two zeros side by side
          STA HOLD
          DEC HOLD
          AND HOLD         ; is there more than one?
          BNE BAD
          TXA
          STA TABLE,Y
          INX
  BAD:    INY
          BNE TRY
          RTS

  BYTE:   LDA $C0EC
          BPL BYTE
          RTS

  MARK:   STA THIRD        ; wait for D5, AA and the byte in A
  MARK1:  JSR BYTE
  MARK2:  CMP #$D5
          BNE MARK1
          JSR BYTE
          CMP #$AA
          BNE MARK2
          JSR BYTE
          CMP THIRD
          BNE MARK2
          RTS

  READ:   LDA #$96
          JSR MARK
          LDY #3
  PAIR:   JSR BYTE         ; volume, track, sector
          SEC
          ROL A
          STA HOLD
          JSR BYTE
          AND HOLD
          STA FIELD-1,Y
          DEY
          BNE PAIR
          CMP SECTOR
          BNE READ         ; it's another one
          LDA #$AD
          JSR MARK
          TYA
          LDY #86
  LOWS:   STY HOLD
  LOW1:   LDY $C0EC
          BPL LOW1
          EOR TABLE,Y
          LDY HOLD
          DEY
          STA LOW,Y
          BNE LOWS
  HIGHS:  STY HOLD
  HIGH1:  LDY $C0EC
          BPL HIGH1
          EOR TABLE,Y
          LDY HOLD
          STA (TO),Y
          INY
          WAITING
          BNE HIGHS
  LAST1:  LDY $C0EC
          BPL LAST1
          EOR TABLE,Y      ; the check: this must give 0
          BNE FAILED
          TAY              ; put the bits together again
  ROUND:  LDX #86
  JOIN:   DEX
          BMI ROUND
          LDA (TO),Y
          LSR LOW,X
          ROL A
          LSR LOW,X
          ROL A
          STA (TO),Y
          INY
          BNE JOIN
          CLC
          RTS
  FAILED: SEC
          RTS
END
