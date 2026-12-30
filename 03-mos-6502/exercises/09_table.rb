require_relative '../labs/09_decoder'

SHAPES = {imp: IMPLIED, acc: IMPLIED, imm: IMMEDIATE, zp: ZERO, zpx: ZERO_I, zpy: ZERO_I,
          abs: ABSOLUTE, absx: ABSOLUTE_I, absy: ABSOLUTE_I, indx: POINT_X,
          indy: POINT_Y, rel: RELATIVE}
ROWS = (0..255).map do |byte|
  name, way = MEANING[byte]
  next 0 if name.nil? || way == :ind

  stores = %w[STA STX STY].include?(name) ? 1 : 0
  changes = %w[ASL LSR ROL ROR INC DEC].include?(name) && way != :acc ? 1 : 0
  by_y = %i[zpy absy indy].include?(way) ? 1 : 0
  SHAPES[way] * 8 + by_y * 4 + stores * 2 + changes
end

class TableDecoder < CIRCT::Component
  include CIRCT::DSL::Memory
  input :code, width: 8
  output :row, width: 7
  memory :rows, depth: 256, width: 7, initial: ROWS
  async_read :row, from: :rows, addr: :code
end

table = TableDecoder.new
gates = Decoder65.new
special = %w[BRK JSR RTI RTS JMP PHA PHP PLA PLP]
MEANING.each do |byte, (name, way)|
  next if special.include?(name)

  drive(table, code: byte)
  drive(gates, code: byte)
  row, = read(table, :row)
  a, b, c, d = read(gates, :way, :by_y, :stores, :changes)
  raise name if row / 8 != a || row % 4 != c * 2 + d
  raise name if %i[zpx zpy absx absy indx indy].include?(way) && row / 4 % 2 != b
end
puts "the same, with #{256 * 7} bits"
