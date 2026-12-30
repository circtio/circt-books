require_relative 'board'

program = MOS::Assembler.new.assemble(<<~'ASM', START)
  SED
  CLC
  LDA #$99
  ADC #$01
  STA $40
  LDA #$12
  ADC #$00
  STA $41
  SEC
  LDA $40
  SBC #$01
  STA $42
  LDA $41
  SBC #$00
  STA $43
  CLD
  CLC
  LDA #$99
  ADC #$01
  STA $44
  BRK
ASM
b = boot(program)
writes = []
100.times do
  rw, addr, byte, flags = sample(b, :rw, :addr, :byte, :reg_p)
  break if b.get_output(:halted) == 1
  writes << [addr, byte, flags] if rw.zero? && addr < 256
  edge(b)
end
writes.each { |row| puts format('%04X %02X %02X', *row) }
raise unless b.get_output(:halted) == 1
raise unless writes == [[64, 0, 0x2f], [65, 0x13, 0x2c],
                         [66, 0x99, 0xac], [67, 0x12, 0x2d], [68, 0x9a, 0xa4]]
