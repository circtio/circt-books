require_relative '04_pins'

class SelectWord < CIRCT::Component
  parameter :width, default: 8
  input :a, width: :width
  input :b, width: :width
  input :sel
  output :y, width: :width

  behavior do
    mask = sel.replicate(port_width(:a))
    y <= (a & ~mask) | (b & mask)
  end
end

if $PROGRAM_NAME == __FILE__
  [4, 8].each do |bits|
    ours = SelectWord.new(width: bits)
    library = H::Mux2.new(width: bits)
    a = 2**bits - 1
    b = 10
    [ours, library].each do |unit|
      drive(unit, a: a, b: b, sel: 0)
      check(unit, y: a)
      drive(unit, a: a, b: b, sel: 1)
      check(unit, y: b)
    end
  end

  bytes = [0xf8, 0x19, 0xa5, 0x5a]
  source = H::Mux4.new(width: 8)
  decoder = H::Decoder2to4.new
  4.times do |index|
    drive(source, a: bytes[0], b: bytes[1], c: bytes[2], d: bytes[3], sel: index)
    check(source, y: bytes[index])
    [0, 1].each do |en|
      drive(decoder, a: index, en: en)
      lines = read(decoder, :y3, :y2, :y1, :y0).join
      puts "#{en} #{index} #{lines} #{source.get_output(:y)}"
    end
  end
end
