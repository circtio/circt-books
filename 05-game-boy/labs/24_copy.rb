require_relative '24_board'
require_relative '17_console'
require_relative '22_figures'

# A bat crosses the picture. Its four numbers are worked out in the
# ordinary RAM, and copied into the memory of the objects in one go.
FLY = <<~'END'
          SHADOW = $C100   ; what the objects should be
          GO = $FF80
          .ORG $40
          JP DONE
          .ORG $100
          LD HL,SHADOW     ; no objects at all
          LD B,160
          XOR A
  EMPTY:  LD (HL+),A
          DEC B
          JR NZ,EMPTY
          LD HL,WAIT       ; ten bytes of program into FF80
          LD C,$80
          LD B,10
  CARRY:  LD A,(HL+)
          LDH (C),A
          INC C
          DEC B
          JR NZ,CARRY
          LD A,$E4
          LDH ($47),A
          LDH ($48),A
          XOR A
          LDH ($0F),A
          INC A
          LDH ($FF),A
          LD A,$97
          LDH ($40),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP

  DONE:   CALL GO
          LD HL,$C000      ; the number of the picture
          INC (HL)
          LD A,(HL)
          LD B,A           ; from the left
          SRL A
          ADD A,20
          LD C,A           ; and from the top
          LD A,B
          AND 8            ; another wing every eight pictures
          SRL A
          SRL A
          ADD A,$70
          LD D,A
          LD HL,SHADOW
          LD E,0
          CALL HALF
          LD A,B
          ADD A,8
          LD B,A
          LD E,$20         ; the other half, in the mirror
          CALL HALF
          RETI

  HALF:   LD A,C
          LD (HL+),A
          LD A,B
          LD (HL+),A
          LD A,D
          LD (HL+),A
          LD A,E
          LD (HL+),A
          RET

  WAIT:   LD A,>SHADOW     ; this runs at FF80
          LDH ($46),A
          LD A,40
          DEC A
          JR NZ,*-1
          RET
END

if $PROGRAM_NAME == __FILE__
  video = window_memory([])
  video[0x700, 80] = figure_tiles
  desk = console(FLY, picture: video, pins: {keys: 0})
  desk.pictures(60)
  desk.save('24_fly')
  desk.run(4) while desk.look(:boy__copying) == 1
  desk.run(4) until desk.look(:boy__copying) == 1
  cycles = 0
  cycles += 1 while desk.run(4) && desk.look(:boy__copying) == 1
  puts "a copy takes #{cycles + 1} cycles"

  # The same without the little program in FF80: call WAIT where it is.
  desk = console(FLY.sub('CALL GO', 'CALL WAIT'), picture: video, pins: {keys: 0})
  desk.pictures(10)
  puts "from the cartridge: PC is #{format('%04X', desk.look(:boy__cpu__pc))}, " \
       "#{desk.look(:boy__cpu__stays) == 1 ? 'asleep' : 'running'}, " \
       "SP is #{format('%04X', desk.look(:boy__cpu__sp))}"
end
