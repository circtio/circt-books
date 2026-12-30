require_relative '25_reset_rom'
require_relative '19_knob_rom'
require_relative '18_tone_rom'
require_relative '08_memory'
require_relative '../../03-mos-6502/labs/03_sum'

WHOLE_ROM = FULL_ROM + TONE_ROM + KNOB_ROM
ROM_NAMES = {}
WHOLE_BYTES = rom_of(WHOLE_ROM, ROM_NAMES)

# A wall, a ball and a bat. It's drawn in blocks, 40 by 40, with four
# lines of text below.
GAME = <<~'END'
  COL = $50                ; the block that we're talking about
  ROW = $51
  COLOR = $52
  X = $53                  ; the ball
  Y = $54
  DX = $55                 ; 1, or FF for the other way
  DY = $56
  BAT = $57                ; its left end
  SCORE = $58
  BALLS = $59
  NEW = $5A

          .ORG $0C00
  START:  JSR HOME
          LDA $C050        ; blocks with text below
          LDA $C053
          LDA $C056
          LDA #0
          STA SCORE
          LDA #3
          STA BALLS
          LDA #0           ; wipe the 40 rows
          STA COLOR
          STA ROW
  WIPE1:  JSR BAR
          INC ROW
          LDA ROW
          CMP #40
          BNE WIPE1
          LDA #4           ; and build the wall, in rows 4 to 9
          STA ROW
  BUILD:  LDY ROW
          LDA PAINTS-4,Y
          STA COLOR
          JSR BAR
          INC ROW
          LDA ROW
          CMP #10
          BNE BUILD

  SERVE:  JSR TELL
          LDA #14
          STA X
          STA Y
          LDA #1
          STA DX
          STA DY

  TURN:   JSR MOVEBAT
          LDA #0           ; take the ball away
          JSR BALL
          JSR FLY
          LDA #15          ; and put it down in its new place
          JSR BALL
          LDA Y
          CMP #39
          BEQ LOST
          LDA SPEED
          JSR WAIT
          JMP TURN

  LOST:   LDA #200
          LDY #40
          JSR SOUND
          LDA #0
          JSR BALL
          DEC BALLS
          BNE SERVE
          JSR TELL
          JMP MON

  PAINTS: .BYTE 1, 9, 13, 12, 6, 3
  SPEED:  .BYTE 90
END

# Blocks: SET gives block COL, ROW the color COLOR, and GET says what
# it has. BAR gives a color to a whole row.
BLOCKS_PART = <<~'END'
  LOOKUP: LDA ROW
          LSR A
          JSR FIND
          LDY COL
          LDA ROW
          LSR A            ; is it the lower half of a letter?
          LDA (BASE),Y
          RTS
  SET:    JSR LOOKUP
          BCS SETLOW
          AND #$F0
          ORA COLOR
          STA (BASE),Y
          RTS
  SETLOW: AND #$0F
          STA (BASE),Y
          LDA COLOR
          ASL A
          ASL A
          ASL A
          ASL A
          ORA (BASE),Y
          STA (BASE),Y
          RTS
  GET:    JSR LOOKUP
          BCC GETUP
          LSR A
          LSR A
          LSR A
          LSR A
  GETUP:  AND #$0F
          RTS
  BAR:    LDA #39
          STA COL
  BAR1:   JSR SET
          DEC COL
          BPL BAR1
          RTS
END

RULES_PART = <<~'END'
  BALL:   STA COLOR
          LDA X
          STA COL
          LDA Y
          STA ROW
          JMP SET

  FLY:    LDA X            ; one step to the side
          CLC
          ADC DX
          CMP #40          ; that's also true for FF
          BCC INSIDE
          JSR TURNX
          LDA X
          CLC
          ADC DX
  INSIDE: STA X
          STA COL
          LDA Y            ; and one up or down
          CLC
          ADC DY
          BPL BELOW
          JSR TURNY
          LDA #1
  BELOW:  STA Y
          STA ROW
          JSR GET
          BEQ FREE         ; there's nothing there
          LDA Y
          CMP #38
          BEQ ONBAT
          LDA #0           ; it's a brick, two blocks wide
          STA COLOR
          LDA COL
          AND #$FE
          STA COL
          JSR SET
          INC COL
          JSR SET
          SED
          LDA SCORE
          CLC
          ADC #1
          STA SCORE
          CLD
          JSR TELL
          LDA #30
          JMP AWAY
  ONBAT:  LDA X            ; the end that it hits sends it that way
          SEC
          SBC BAT
          CMP #2
          BEQ MIDDLE
          LDA #1
          BCS SIDE
          LDA #$FF
  SIDE:   STA DX
  MIDDLE: LDA #60
  AWAY:   LDY #2
          JSR SOUND
          LDA Y            ; one step back
          SEC
          SBC DY
          STA Y
  TURNY:  LDA #0
          SEC
          SBC DY
          STA DY
  FREE:   RTS
  TURNX:  LDA #0
          SEC
          SBC DX
          STA DX
          RTS

  SOUND:  STA PITCH
          STY TIME+1
          JMP TONE

  MOVEBAT: LDX #0
          JSR PREAD        ; 0 to 255
          TYA
          LSR A
          LSR A
          LSR A
          STA NEW
          TYA
          ASL A
          ROL A
          ROL A
          AND #3
          CLC
          ADC NEW          ; 0 to 34
          STA BAT
          LDA #38
          STA ROW
          LDX #39
  BATCOL: STX COL
          TXA
          SEC
          SBC BAT
          CMP #5           ; it's five blocks wide
          LDA #0
          BCS NOBAT
          LDA #14
  NOBAT:  STA COLOR
          JSR SET
          LDX COL
          DEX
          BPL BATCOL
          RTS

  TELL:   LDA #21          ; the text below
          STA CV
          JSR FIND
          LDA #0
          STA CH
          LDX #0
  TELL1:  LDA WORDS,X
          BEQ TELL2
          ORA #$80
          JSR COUT
          INX
          BNE TELL1
  TELL2:  LDA #8
          STA CH
          LDA SCORE
          JSR PRBYTE
          LDA #19
          STA CH
          LDA BALLS
          JMP PRBYTE
  WORDS:  .BYTE "  SCORE      BALLS", 0
END

def game_bytes(speed: 90)
  text = (GAME + BLOCKS_PART + RULES_PART).sub('SPEED:  .BYTE 90',
                                               "SPEED:  .BYTE #{speed}")
  assemble(text, ROM_NAMES.dup).fetch(0x0c00)
end

puts "the game takes #{game_bytes.length} bytes" if $PROGRAM_NAME == __FILE__
