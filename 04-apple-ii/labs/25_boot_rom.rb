require_relative '../../03-mos-6502/labs/03_sum'

# The 256 bytes in the ROM of the disk card. They read sector 0 of
# track 0 to 0800 and jump to 0801. READER is left behind for the
# program that's been read, so that it can go on with the same READ.
BOOT_ROM = <<~'END'
  PTR = $26                ; where the bytes go
  SLOT = $2B               ; 60 for slot 6
  READER = $2C             ; the address of READ
  HOLD = $3C
  SECTOR = $3D
  THIRD = $3E
  TRACK = $41
  FIELD = $42
  LOW = $0300
  TABLE = $02D6
  WAIT = $FCA8

          .ORG $C600
          LDX #$20         ; these three do nothing. They're a sign
          LDY #$00         ; that this card can start the computer.
          LDX #$03
          JSR $FF58        ; there's an RTS. Where did we come from?
          TSX
          LDA $0100,X
          STA READER+1
          ASL A
          ASL A
          ASL A
          ASL A
          STA SLOT
          TAX
          LDA $C089,X      ; motor on
          LDY #80          ; 80 half tracks outwards, to the stop
  STEP:   TYA
          AND #3
          ASL A
          ORA SLOT
          TAX
          LDA $C081,X      ; a magnet on
          LDA #$30
          JSR WAIT
          LDA $C080,X      ; and off
          DEY
          BPL STEP

          LDX #0           ; the table, as in Chapter 24
          LDY #$96
  TRY:    TYA
          STA HOLD
          ASL A
          AND HOLD
          ASL A
          BEQ BAD
          TYA
          EOR #$FF
          STA HOLD
          ASL A
          AND HOLD
          STA HOLD
          DEC HOLD
          AND HOLD
          BNE BAD
          TXA
          STA TABLE,Y
          INX
  BAD:    INY
          BNE TRY

          STY PTR
          STY SECTOR
          STY TRACK
          LDA #<READ
          STA READER
          LDA #$08
          STA PTR+1
          JSR READ
          JMP $0801

  READ:   LDX SLOT         ; sector SECTOR of track TRACK to PTR
          LDA #$96
          JSR MARK
          LDY #3
  PAIR:   JSR BYTE
          SEC
          ROL A
          STA HOLD
          JSR BYTE
          AND HOLD
          STA FIELD-1,Y
          DEY
          BNE PAIR
          CMP SECTOR
          BNE READ
          LDA FIELD+1
          CMP TRACK
          BNE READ
          LDA #$AD
          JSR MARK
          TYA
          LDY #86
  LOWS:   STY HOLD
  LOW1:   LDY $C08C,X
          BPL LOW1
          EOR TABLE,Y
          LDY HOLD
          DEY
          STA LOW,Y
          BNE LOWS
  HIGHS:  STY HOLD
  HIGH1:  LDY $C08C,X
          BPL HIGH1
          EOR TABLE,Y
          LDY HOLD
          STA (PTR),Y
          INY
          BNE HIGHS
  LAST1:  LDY $C08C,X
          BPL LAST1
          EOR TABLE,Y
          BNE READ         ; the check is wrong: try again
          TAY
  ROUND:  LDX #86
  JOIN:   DEX
          BMI ROUND
          LDA (PTR),Y
          LSR LOW,X
          ROL A
          LSR LOW,X
          ROL A
          STA (PTR),Y
          INY
          BNE JOIN
          RTS

  MARK:   STA THIRD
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

  BYTE:   LDA $C08C,X
          BPL BYTE
          RTS
END

def boot_card
  bytes = assemble(BOOT_ROM).fetch(0xc600)
  raise "#{bytes.length} bytes don't fit" if bytes.length > 256

  bytes + [0] * (256 - bytes.length)
end

puts "#{assemble(BOOT_ROM)[0xc600].length} bytes" if $PROGRAM_NAME == __FILE__
