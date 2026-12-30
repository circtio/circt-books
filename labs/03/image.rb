require_relative 'pins'

START = 0x8000
DATA_BASE = 0x02fe
VALUES = [0x7f, 0x01, 0xaa].freeze
SUM = <<~'ASM'
  JSR SUM3
  STA $40
  BRK
  SUM3:
  LDX #$00
  LDA #$00
  AGAIN:
  CLC
  ADC $02FE,X
  INX
  CPX #$03
  BNE AGAIN
  RTS
ASM
IMAGE = MOS::Assembler.new.assemble(SUM, START).freeze

if __FILE__ == $PROGRAM_NAME
  expected = [0x20, 0x06, 0x80, 0x85, 0x40, 0x00,
              0xa2, 0, 0xa9, 0, 0x18, 0x7d, 0xfe, 2, 0xe8,
              0xe0, 3, 0xd0, 0xf7, 0x60]
  raise IMAGE.inspect unless IMAGE == expected
  rom = MOS::Memory.new('rom')
  rom.load_program(IMAGE, START)
  puts MOS::Disassembler.disassemble(rom, START, 11)
  puts format('Expected byte %02X', VALUES.sum & 255)
end
