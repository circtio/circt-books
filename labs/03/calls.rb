require_relative 'board'

program = MOS::Assembler.new.assemble(<<~'ASM', 0x80f8)
  LDX #$00
  TXS
  LDA #$81
  JSR SUB
  TSX
  STA $41
  BRK
  SUB:
  PHA
  PHP
  LDA #$00
  PLP
  PLA
  RTS
ASM

b = boot(program, 0x80f8)
writes = []
reads = []
100.times do
  addr, rw, byte, pc, sync = sample(b, :addr, :rw, :byte, :reg_pc, :sync)
  break if sync == 1 && pc == 0x8103
  writes << [addr, byte] if rw == 0
  reads << addr if rw == 1 && (0x100..0x1ff).cover?(addr)
  edge(b)
end
writes.each { |a, d| puts format('W %04X %02X', a, d) }
puts reads.map { |a| format('%04X', a) }.join(' ')
p sample(b, :reg_a, :reg_x, :reg_sp, :reg_pc, :reg_p)
expected = [[0x100, 0x80], [0x1ff, 0xff], [0x1fe, 0x81],
            [0x1fd, 0xb4], [0x41, 0x81]]
raise 'writes' unless writes == expected
raise 'reads' unless reads == expected.take(4).reverse.map(&:first)
raise 'restored' unless sample(b, :reg_a, :reg_x, :reg_sp, :reg_pc, :reg_p) ==
                       [0x81, 0, 0, 0x8103, 0x26]
