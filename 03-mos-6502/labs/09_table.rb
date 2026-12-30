require_relative '09_decoder'

SHAPES = {imp: IMPLIED, acc: IMPLIED, imm: IMMEDIATE, zp: ZERO, zpx: ZERO_I, zpy: ZERO_I,
          abs: ABSOLUTE, absx: ABSOLUTE_I, absy: ABSOLUTE_I, indx: POINT_X,
          indy: POINT_Y, rel: RELATIVE}

# These have ways of their own of using the memory.
SPECIAL = %w[BRK JSR RTI RTS JMP PHA PHP PLA PLP]

decoder = Decoder65.new
tried = 0
MEANING.each do |byte, (name, way)|
  next if SPECIAL.include?(name)

  stores = %w[STA STX STY].include?(name) ? 1 : 0
  changes = %w[ASL LSR ROL ROR INC DEC].include?(name) && way != :acc ? 1 : 0
  by_y = %i[zpy absy indy].include?(way) ? 1 : 0
  drive(decoder, code: byte)
  check(decoder, way: SHAPES[way], stores: stores, changes: changes)
  check(decoder, by_y: by_y) if %i[zpx zpy absx absy indx indy].include?(way)
  tried += 1
end
puts "#{tried} instructions, and the decoder finds the number in the right way for all of them"
