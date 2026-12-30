require_relative '07_letters'
require_relative '08_asm'
require_relative '21_read'
require_relative '22_figures'
require_relative '29_notes'

# The variables are at the end of the memory, where LDH reaches them in
# three cycles.
VARIABLES = <<~'END'
          GO = $FF80       ; the little program that copies the objects
          READY = $FF90    ; a picture is over
          STATE = $FF91    ; 0 title, 1 flying, 2 over
          SCROLL = $FF92
          HEIGHT = $FF93   ; of the bat: a fraction, and whole dots
          SPEED = $FF95    ; the same for its speed, downward
          HELD = $FF97     ; the buttons, in the last picture
          PRESSED = $FF98  ; those that have just gone down
          SCORE = $FF99    ; four digits
          BEST = $FF9B
          SEED = $FF9D
          TOGO = $FF9E     ; columns until the next pillar is over
          GAP = $FF9F
          BANK = $FFA0
          NEWCOL = $FFA1   ; which column has to be drawn, or FF
          FLAPS = $FFA2
          STEP = $FFA3     ; of the music
          TIME = $FFA4
          SHADOW = $C100   ; 40 objects
          TOPS = $C200     ; for each column: how many rows of rock above
          FLOORS = $C220   ; and in which row the lower rock begins
END

VECTORS = <<~'END'
          .ORG $40
          JP DONE
          .ORG $50
          JP BEAT
          .ORG $100
          JP START
          .ORG $134
          .BYTE "NIGHT WINGS"
          .ORG $147
          .BYTE 3,2,2      ; the chip, 128K of ROM, 8K of RAM
END

SETUP = <<~'END'
          .ORG $150
  START:  DI
          LD SP,$DFFF
          CALL DARK
          LD HL,$C000      ; clear the RAM
          LD BC,$1000
          CALL CLEAR
          LD HL,$FF90
          LD BC,$20
          CALL CLEAR
          LD HL,WAIT       ; the little program goes to FF80
          LD DE,GO
          LD BC,10
          CALL COPY
          LD A,1
          LD ($2000),A     ; the pictures are in bank 1
          LDH (BANK),A
          LD HL,TILES
          LD DE,$8000
          LD BC,2048
          CALL COPY
          LD HL,$9C00      ; the window: spaces, and then the words
          LD BC,1024
          LD A,32
          CALL FILL
          LD HL,WORDS
          LD DE,$9C00
          LD BC,128
          CALL COPY
          CALL LOADBEST
          CALL CAVE
          LD HL,TITLE
          LD DE,$9844
          LD BC,12
          CALL COPY
          LD A,%PALETTE%
          LDH ($47),A
          LD A,$E4
          LDH ($48),A
          LD A,7
          LDH ($4B),A
          LD A,120
          LDH ($4A),A      ; two rows of the window can be seen
          LD A,60
          LDH (HEIGHT+1),A
          LD A,$FF
          LDH (NEWCOL),A
          CALL LOUD
          XOR A
          LDH ($0F),A
          LD A,5
          LDH ($FF),A      ; the end of the picture, and the timer
          LD A,$F7
          LDH ($40),A
          EI

  LOOP:   HALT             ; once around for each picture
          NOP
          LDH A,(READY)
          AND A
          JR Z,LOOP
          XOR A
          LDH (READY),A
          CALL BUTTONS
          LDH A,(STATE)
          AND A
          CALL Z,ONTITLE
          LDH A,(STATE)
          CP 1
          CALL Z,ONWING
          LDH A,(STATE)
          CP 2
          CALL Z,OVER
          CALL SHOWBAT
          JR LOOP
END

HELPERS = <<~'END'
  CLEAR:  XOR A
  FILL:   LD D,A           ; BC boxes from HL on get the byte in A
  FILL1:  LD A,D
          LD (HL+),A
          DEC BC
          LD A,B
          OR C
          JR NZ,FILL1
          RET

  COPY:   LD A,(HL+)       ; BC bytes from HL to DE
          LD (DE),A
          INC DE
          DEC BC
          LD A,B
          OR C
          JR NZ,COPY
          RET

  DARK:   LDH A,($40)      ; the panel goes off, but only at line 145
          BIT 7,A
          RET Z
  DARK1:  LDH A,($44)
          CP 145
          JR NZ,DARK1
          XOR A
          LDH ($40),A
          RET

  WAIT:   LD A,>SHADOW
          LDH ($46),A
          LD A,40
          DEC A
          JR NZ,*-1
          RET

  BUTTONS: CALL KEYS       ; B has what's down now
          LDH A,(HELD)
          CPL
          AND B            ; down now, but not before
          LDH (PRESSED),A
          LD A,B
          LDH (HELD),A
          RET
END

DONE = <<~'END'
  DONE:   PUSH AF
          PUSH BC
          PUSH DE
          PUSH HL
          CALL GO          ; first what can't wait: the objects,
          LDH A,(SCROLL)
          LDH ($43),A
          LDH A,(NEWCOL)
          CP $FF
          CALL NZ,DRAWCOL  ; the new column of the cave,
          LD A,$FF
          LDH (NEWCOL),A
          LD HL,$9C06      ; and the score
          LDH A,(SCORE+1)
          CALL DIGITS
          LDH A,(SCORE)
          CALL DIGITS
          LD HL,$9C10
          LDH A,(BEST+1)
          CALL DIGITS
          LDH A,(BEST)
          CALL DIGITS
          LD A,1
          LDH (READY),A
          POP HL
          POP DE
          POP BC
          POP AF
          RETI

  DIGITS: LD B,A           ; two digits into the map
          SWAP A
          CALL DIGIT
          LD A,B
  DIGIT:  AND 15
          ADD A,'0'
          LD (HL+),A
          RET
END

CAVE = <<~'END'
  ROCK = 112
  UPPER = 113
  LOWER = 114

  CAVE:   LD C,31          ; 32 columns without any pillars
  CAVE1:  LD B,0
          LD HL,TOPS
          ADD HL,BC
          LD (HL),1
          LD HL,FLOORS
          ADD HL,BC
          LD (HL),16
          LD A,C
          PUSH BC
          CALL DRAWCOL
          POP BC
          DEC C
          BIT 7,C
          JR Z,CAVE1
          RET

  DRAWCOL: LD C,A          ; draw column A from the two tables
          LD B,0
          LD HL,TOPS
          ADD HL,BC
          LD D,(HL)
          LD HL,FLOORS
          ADD HL,BC
          LD E,(HL)
          LD HL,$9800
          ADD HL,BC        ; the box at the top of the column
          LD BC,32
          LD A,E           ; how many rows are free
          SUB D
          LD E,A
  ABOVE:  DEC D
          JR Z,EDGE
          LD (HL),ROCK
          ADD HL,BC
          JR ABOVE
  EDGE:   LD (HL),UPPER
          ADD HL,BC
          LD A,' '
  FREE:   LD (HL),A
          ADD HL,BC
          DEC E
          JR NZ,FREE
          LD (HL),LOWER
  BELOW:  ADD HL,BC
          LD A,H           ; 17 rows: until 9A20
          CP $9A
          JR C,BELOW1
          BIT 5,L
          RET NZ
  BELOW1: LD (HL),ROCK
          JR BELOW

  PLAN:   LDH A,(TOGO)     ; think of the next column, number A
          DEC A
          JR NZ,PLAN1
          CALL DICE        ; a new pillar, 12 columns after the last one
          AND 7
          ADD A,2
          LDH (GAP),A
          LD A,12
  PLAN1:  LDH (TOGO),A
          LD DE,$1001      ; free: rock above row 1 and from row 16 on
          CP 4
          JR NC,PLAN2
          LDH A,(GAP)      ; the last three of the twelve are a pillar
          LD E,A
          ADD A,6
          LD D,A
  PLAN2:  LDH A,(NEWCOL)
          LD C,A
          LD B,0
          LD HL,TOPS
          ADD HL,BC
          LD (HL),E
          LD HL,FLOORS
          ADD HL,BC
          LD (HL),D
          RET

  DICE:   LDH A,(SEED)     ; five times as much, and what the clock says
          LD B,A
          ADD A,A
          ADD A,A
          ADD A,B
          LD B,A
          LDH A,($04)
          ADD A,B
          LDH (SEED),A
          SWAP A
          RET
END

PLAY = <<~'END'
  ONTITLE: LDH A,(PRESSED)
          AND 9            ; A or start
          RET Z
  NEWGAME: DI
          CALL DARK
          CALL CAVE
          XOR A
          LDH (SCROLL),A
          LDH (SCORE),A
          LDH (SCORE+1),A
          LDH (SPEED),A
          LDH (SPEED+1),A
          LD A,12
          LDH (TOGO),A
          LD A,5           ; the first gap isn't up to the dice
          LDH (GAP),A
          LD A,50
          LDH (HEIGHT+1),A
          LD A,136
          LDH ($4A),A      ; one row of the window
          LD A,1
          LDH (STATE),A
          LD A,$F7
          LDH ($40),A
          EI
          RET

  ONWING: LDH A,(PRESSED)
          BIT 0,A
          JR Z,FALL
          LD A,<-$0240     ; a flap: upward with 2 1/4 dots
          LDH (SPEED),A
          LD A,>-$0240
          LDH (SPEED+1),A
          CALL FLAP
  FALL:   LDH A,(SPEED)    ; every picture 1/8 dot faster downward
          ADD A,$20
          LDH (SPEED),A
          LD E,A
          LDH A,(SPEED+1)
          ADC A,0
          LDH (SPEED+1),A
          LD D,A
          LDH A,(HEIGHT)   ; and the height changes by the speed
          ADD A,E
          LDH (HEIGHT),A
          LDH A,(HEIGHT+1)
          ADC A,D
          LDH (HEIGHT+1),A

          LD HL,SCROLL
          INC (HL)
          LD A,(HL)
          AND 7
          JR NZ,CRASH
          LD A,(HL)        ; a new column comes in on the right
          SRL A
          SRL A
          SRL A
          ADD A,20
          AND 31
          LDH (NEWCOL),A
          CALL PLAN
          CALL COUNT

  CRASH:  LDH A,(SCROLL)   ; is there rock at either wing?
          ADD A,42
          CALL TOUCH
          LDH A,(SCROLL)
          ADD A,53
  TOUCH:  SRL A
          SRL A
          SRL A
          LD C,A
          LD B,0
          LD HL,TOPS
          ADD HL,BC
          LD A,(HL)
          ADD A,A
          ADD A,A
          ADD A,A
          LD D,A           ; so many dots of rock above
          LDH A,(HEIGHT+1)
          ADD A,3
          CP D
          JR C,HIT
          LD HL,FLOORS
          ADD HL,BC
          LD A,(HL)
          ADD A,A
          ADD A,A
          ADD A,A
          LD D,A
          LDH A,(HEIGHT+1)
          ADD A,12
          CP D
          RET C
  HIT:    LD A,2
          LDH (STATE),A
          LD A,104
          LDH ($4A),A      ; all four rows of the window
          CALL THUD
          JP SAVEBEST

  COUNT:  LDH A,(SCROLL)   ; is a pillar just behind the bat?
          SRL A
          SRL A
          SRL A
          ADD A,4
          CALL ISROCK
          RET NZ           ; not if there's still rock
          DEC C
          LD A,C
          CALL ISROCK
          RET Z            ; and only if there was some before
          LDH A,(SCORE)
          ADD A,1          ; INC wouldn't tell DAA about the carry
          DAA
          LDH (SCORE),A
          LDH A,(SCORE+1)
          ADC A,0
          DAA
          LDH (SCORE+1),A
          JP PING

  ISROCK: AND 31           ; Z if column A is free
          LD C,A
          LD B,0
          LD HL,TOPS
          ADD HL,BC
          LD A,(HL)
          DEC A
          RET

  OVER:   LDH A,(PRESSED)
          BIT 3,A
          JP NZ,NEWGAME
          RET
END

BATS = <<~'END'
  SHOWBAT: LD HL,SHADOW    ; two tall objects, side by side
          LDH A,(FLAPS)
          INC A
          LDH (FLAPS),A
          AND 8            ; the wings move every eight pictures
          SRL A
          ADD A,116
          LD D,A
          LDH A,(HEIGHT+1)
          ADD A,16
          LD E,A
          LD (HL+),A
          LD A,48
          LD (HL+),A
          LD A,D
          LD (HL+),A
          XOR A
          LD (HL+),A
          LD A,E
          LD (HL+),A
          LD A,56
          LD (HL+),A
          LD A,D
          LD (HL+),A
          LD (HL),$20      ; the other half in the mirror
          RET
END

SAVING = <<~'END'
  ; The cartridge RAM: 4B, 42, and then the best score
  LOADBEST: LD A,$0A
          LD ($0000),A
          LD A,($A000)
          CP $4B
          JR NZ,NOBEST     ; never used: the battery is new
          LD A,($A001)
          CP $42
          JR NZ,NOBEST
          LD A,($A002)
          LDH (BEST),A
          LD A,($A003)
          LDH (BEST+1),A
  NOBEST: XOR A
          LD ($0000),A
          RET

  SAVEBEST: LDH A,(BEST)   ; is the score higher?
          LD B,A
          LDH A,(SCORE)
          SUB B
          LDH A,(BEST+1)
          LD B,A
          LDH A,(SCORE+1)
          SBC A,B
          RET C
          LD A,$0A         ; unlock, write, lock
          LD ($0000),A
          LD A,$4B
          LD ($A000),A
          LD A,$42
          LD ($A001),A
          LDH A,(SCORE)
          LDH (BEST),A
          LD ($A002),A
          LDH A,(SCORE+1)
          LDH (BEST+1),A
          LD ($A003),A
          JR NOBEST
END

NOISES = <<~'END'
  FLAP:   LD HL,FLAPPING   ; voice 1 is for these
          JR ONE
  PING:   LD HL,PINGING
  ONE:    LD C,$10
          LD B,5
  ONE1:   LD A,(HL+)
          LDH (C),A
          INC C
          DEC B
          JR NZ,ONE1
          RET
  FLAPPING: .BYTE $1C,$B0,$81,$00,$C2
  PINGING: .BYTE $00,$90,$A1,$83,$87

  THUD:   LD A,1
          LDH ($20),A
          LD A,$F3
          LDH ($21),A
          LD A,$63
          LDH ($22),A
          LD A,$80
          LDH ($23),A
          RET

  LOUD:   LD A,$80
          LDH ($26),A
          LD A,$77
          LDH ($24),A
          LD A,$FF
          LDH ($25),A
          LD A,2           ; the shape is with the music, in bank 2
          LD ($2000),A
          LD HL,SHAPE
          LD DE,$FF30
          LD BC,16
          CALL COPY
          LDH A,(BANK)
          LD ($2000),A
          LD A,$80
          LDH ($1A),A
          LD A,$40
          LDH ($1C),A
          LD A,1
          LDH (TIME),A
          XOR A
          LDH ($06),A      ; 64 beats in a second
          LD A,7
          LDH ($07),A
          RET

  BEAT:   PUSH AF
          PUSH HL
          LD HL,TIME
          DEC (HL)
          JR NZ,LATER
          LD (HL),12
          PUSH BC
          PUSH DE
          LD A,2           ; whatever bank is there now,
          LD ($2000),A
          CALL NOTE
          LDH A,(BANK)     ; has to be there afterwards
          LD ($2000),A
          POP DE
          POP BC
  LATER:  POP HL
          POP AF
          RETI

  NOTE:   LDH A,(STEP)
          LD E,A
          ADD A,2          ; two bytes for each note
          AND 31
          LDH (STEP),A
          LD D,0
          LD HL,MELODY
          ADD HL,DE
          LD A,(HL+)
          LD H,(HL)
          LD L,A
          OR H
          JR Z,LOW
          LD A,$40
          LDH ($16),A
          LD A,$62
          LDH ($17),A
          LD A,L
          LDH ($18),A
          LD A,H
          OR $80
          LDH ($19),A
  LOW:    LD HL,BASS
          ADD HL,DE
          LD A,(HL+)
          LD H,(HL)
          LD L,A
          OR H
          RET Z
          LD A,L
          LDH ($1D),A
          LD A,H
          OR $80
          LDH ($1E),A
          RET
END

# The rock: a full tile, one with its lower edge, one with its upper edge
ROCKS = [%w[
  o-ooo-oo
  oooo-ooo
  -oo-ooo-
  ooooo-oo
  o-oo-oo-
  ooo-oooo
  -ooooo-o
  oo-oo-oo
], %w[
  o-ooo-oo
  oooo-ooo
  -oo-ooo-
  ooooo-oo
  oooo.ooo
  .oo..oo.
  .o....o.
  ........
], %w[
  ........
  ..o....o
  .oo.o.oo
  oooo.ooo
  oo-ooo-o
  ooooo-oo
  -oo-oooo
  ooo-oo-o
]]

def row_of_bytes(bytes) = bytes.each_slice(16).map { |r| " .BYTE #{r.join(',')}\n" }.join

# Bank 1: 128 tiles. The letters are where ASCII has them, from 32 to 95.
def game_tiles
  letters = letter_tiles
  tiles = [0] * 2048
  (32..95).each { |code| tiles[16 * code, 16] = letters[16 * (code % 64), 16] }
  tiles[16 * 112, 48] = ROCKS.flat_map { |rows| tile_bytes(rows) }
  tiles[16 * 116, 32] = tile_bytes(BAT[0])
  tiles[16 * 120, 32] = tile_bytes(BAT[1])
  tiles
end

DATA = <<~END
          .BANK 1
  TILES:
  #{row_of_bytes(game_tiles)}
          .BANK 2
  MELODY:
  #{words(MELODY)}
  BASS:
  #{words(BASS)}
  SHAPE:  .BYTE $01,$23,$45,$67,$89,$AB,$CD,$EF
          .BYTE $FE,$DC,$BA,$98,$76,$54,$32,$10
END

WORDS = <<~'END'
  TITLE:  .BYTE "NIGHT WINGS "
  WORDS:  .BYTE "SCORE 0000 BEST 0000            "
          .BYTE "    PRESS START                 "
          .BYTE "                                "
          .BYTE "     GAME OVER                  "
END

GAME = [VARIABLES, VECTORS, SETUP.sub('%PALETTE%', '$E4'), HELPERS, DONE, CAVE,
        PLAY, BATS, SAVING, NOISES, READ_KEYS, WORDS, DATA].join("\n")

# The ROM. For experiments, some pieces of the text can be replaced.
def game(changes = {})
  text = changes.reduce(GAME) do |all, (from, to)|
    raise "#{from} isn't there" unless all.include?(from)

    all.sub(from) { to }
  end
  asm(text, names = {}, size: 131_072).tap { @game_names = names }
end

if $PROGRAM_NAME == __FILE__
  rom = game
  code = rom[0, 0x4000].rindex { |byte| byte != 0 } + 1 - 0x150
  puts "#{code} bytes of program and words, #{GAME.lines.length} lines"
end
