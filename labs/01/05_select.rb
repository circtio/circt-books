require_relative '02_pins'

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

[1, 4, 8].each do |w|
  built = SelectWord.new(width: w)
  lib = H::Mux2.new(width: w)
  [0, 1].each do |sel|
    a = (1 << w) - 1
    b = 0x2a & a
    [built, lib].each do |unit|
      drive(unit, a: a, b: b, sel: sel)
      check(unit, y: [a, b][sel])
    end
  end
end
decoder = H::Decoder2to4.new
source = H::Mux4.new(width: 8)
bank = [0xf8, 0x19, 0xa5, 0x5a]
4.times do |index|
  drive(source, a: bank[0], b: bank[1], c: bank[2], d: bank[3], sel: index)
  check(source, y: bank[index])
  [0, 1].each do |en|
    drive(decoder, a: index, en: en)
    bits = read(decoder, :y3, :y2, :y1, :y0)
    raise 'enable' unless bits.join.to_i(2) == (en << index)
    puts "#{en} #{index} #{bits.join} #{source.get_output(:y)}"
  end
end
