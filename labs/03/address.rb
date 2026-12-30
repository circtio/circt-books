require_relative 'pins'
a = MOS::AddressGenerator.new('target')
drive(a, operand_lo: 0xfe, operand_hi: 2, x_reg: 2, y_reg: 3,
      indirect_lo: 0xfd, indirect_hi: 0x7f, pc: 0x8001, sp: 0xff)
want = [
  0, 0, 0, 0x00fe, 0, 1, 0x02fe, 0x0300, 0x0301,
  0x7ffd, 0x7ffd, 0x8000, 0x7fff, 0x01ff
]
want.each_with_index do |addr, mode|
  drive(a, mode: mode)
  got = sample(a, :eff_addr, :page_cross, :is_zero_page)
  crossing = [7, 8, 11, 12].include?(mode) ? 1 : 0
  zp = (3..5).cover?(mode) ? 1 : 0
  raise [mode, got].inspect unless got == [addr, crossing, zp]
  puts format('%X %04X %d %d', mode, *got)
end
drive(a, mode: Dec::MODE_ABSOLUTE_X, operand_hi: 255)
raise 'wrap' unless sample(a, :eff_addr, :page_cross) == [0, 1]

ptr = MOS::IndirectAddressCalc.new('pointer')
cases = [
  [Dec::MODE_INDIRECT, 0xfe, 0x12fe, 0x12ff],
  [Dec::MODE_INDIRECT, 0xff, 0x12ff, 0x1200],
  [Dec::MODE_INDEXED_IND, 0xfd, 0x00ff, 0],
  [Dec::MODE_INDEXED_IND, 0xfe, 0, 1],
  [Dec::MODE_INDIRECT_IDX, 0xff, 0x00ff, 0]
]
cases.each do |mode, low, first, second|
  drive(ptr, mode: mode, operand_hi: 0x12, operand_lo: low, x_reg: 2)
  raise unless sample(ptr, :ptr_addr_lo, :ptr_addr_hi) == [first, second]
end
