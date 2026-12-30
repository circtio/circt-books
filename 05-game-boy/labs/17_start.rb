require_relative '02_desk'
require_relative '17_board'
require_relative '17_boot_rom'

HELLO = <<~'END'
          .ORG $100
          LD HL,$9A05
          LD DE,TEXT
  WAIT:   LDH A,($44)      ; write only while the picture rests
          CP 145
          JR NZ,WAIT
  NEXT:   LD A,(DE)
          AND A
          JR Z,STOP
          LD (HL+),A
          INC DE
          JR NEXT
  STOP:   JR STOP
  TEXT:   .BYTE 1,2,3,4,0
END

desk = Pocket.new(Console, {boy__boot__bytes: boot_rom, cart__rom: asm(HELLO)})
pictures = 0
until desk.look(:boy__booting) == 0
  desk.pictures(1)
  pictures += 1
  desk.save('17_slide') if pictures == 60
end
puts "the cartridge has its turn after #{pictures} pictures"
desk.pictures(3)
desk.save('17_hello')
