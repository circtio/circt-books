require_relative 'transactions'
require_relative 'raster'

TERMINAL = [
  0x2c, 0x51, 0xc0, # 0200 BIT $C051
  0xa9, 0,          # 0203 LDA #0
  0x85, 0,          # 0205 STA $00
  0xa9, 4,          # 0207 LDA #4
  0x85, 1,          # 0209 STA $01
  0xa0, 37,         # 020B LDY #37
  0xa9, 0xbe,       # 020D LDA #$BE
  0x91, 0,          # 020F STA ($00),Y
  0xc8,             # 0211 INY
  0xad, 0, 0xc0,    # 0212 LDA $C000
  0x10, 0xfb,       # 0215 BPL $0212
  0x2c, 0x10, 0xc0, # 0217 BIT $C010
  0x91, 0,          # 021A STA ($00),Y
  0xc8,             # 021C INY
  0xc0, 40,         # 021D CPY #40
  0xd0, 0xf1,       # 021F BNE $0212
  0xa0, 0,          # 0221 LDY #0
  0xa5, 0,          # 0223 LDA $00
  0x49, 0x80,       # 0225 EOR #$80
  0x85, 0,          # 0227 STA $00
  0x2c, 0x30, 0xc0, # 0229 BIT $C030
  0x4c, 0x12, 0x02  # 022C JMP $0212
].freeze

if __FILE__ == $PROGRAM_NAME
  events = scans(0x1c, 0x32, 0x1e)
  lab, writes, clears, = transactions(TERMINAL, events, 2290)
  writes.each { |row| puts format('%4d %04X %02X %d', *row) }
  p clears
  expected = [[0, 0], [1, 4], [0x425, 0xbe], [0x426, 0xc1],
              [0x427, 0xc2], [0, 0x80], [0x480, 0xb2]]
  raise 'stores' unless writes.map { |t, a, d, w| [a, d] } == expected
  raise 'ack' unless clears.size == 3
  raise 'click' unless lab.board.get_output(:speaker) == 1
  raise 'row 8' unless lab.memory[cell_address(8, 0)].zero?
  [0, 1].each do |row|
    bytes = lab.memory[cell_address(row, 0), 40]
    puts bytes.map { |v| v.zero? ? '.' : (v & 127).chr }.join
  end
end
