require_relative '21_board'
require_relative '17_console'

# Write 0 to 255 into the map as fast as possible, without looking
# whether the memory is free. Tile n looks like the number n in stripes.
RASH = <<~'END'
          .ORG $100
          LD A,$E4
          LDH ($47),A
          LD A,$91
          LDH ($40),A
          LD HL,$9800
          LD BC,0
          LD A,1
  NEXT:   LD (HL+),A
          DEC B
          JR NZ,NEXT
          DEC C
          LD B,0
          LD D,2
          LD A,H
          CP $9A
          LD A,1
          JR NZ,NEXT
  STOP:   JR STOP
END
# Tile 0 is white and tile 1 is black.
desk = console(RASH, picture: [0] * 16 + [255] * 16 + [0] * 8160, pins: {keys: 0})
desk.pictures(3)
desk.save('20_lock')
