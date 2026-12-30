require_relative '18_board'
require_relative '17_console'

# Eight banks, and in each of them, at 4000, the number that it has.
PROGRAM = <<~'END'
          BANK = $2000
          .ORG $100
          LD HL,$C000
          LD C,0
  NEXT:   LD A,C
          LD (BANK),A      ; to the chip in the cartridge
          LD A,($4000)
          LD (HL+),A
          INC C
          LD A,C
          CP 8
          JR NZ,NEXT

          LD A,($A000)     ; the RAM of the cartridge, locked
          LD (HL+),A
          LD A,$0A         ; unlock it
          LD ($0000),A
          LD A,42
          LD ($A000),A
          LD A,($A000)
          LD (HL+),A
          XOR A            ; and lock it again
          LD ($0000),A
          LD A,($A000)
          LD (HL),A
  STOP:   JR STOP
END

rom = asm(PROGRAM)
(1..7).each { |bank| rom[bank * 0x4000] = bank }
rom = rom.map { |byte| byte || 0 } + [0] * (131_072 - rom.length)
desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: rom})
seen = desk.writes(0xc000..0xc00a, 500).map { |_, byte| byte }
puts "at 4000, bank by bank: #{seen.first(8).join(' ')}"
puts "the RAM: #{seen.drop(8).map { |byte| format('%02X', byte) }.join(' ')}"
raise 'wrong' unless seen == [1, 1, 2, 3, 4, 5, 6, 7, 0xff, 42, 0xff]
