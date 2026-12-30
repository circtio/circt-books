require_relative '../../labs/01/10_flags'

class WideSub < CIRCT::Component
  input :a, width: 16
  input :b, width: 16
  output :diff, width: 16
  output :c
  output :v
  output :z
  wire :between
  wire :zero
  %i[al ah bl bh dl dh].each { |name| wire name, width: 8 }

  instance :low, H::Subtractor, width: 8
  instance :high, H::Subtractor, width: 8
  port :al => [:low, :a]
  port :bl => [:low, :b]
  port :zero => [:low, :bin]
  port [:low, :diff] => :dl
  port [:low, :bout] => :between
  port :ah => [:high, :a]
  port :bh => [:high, :b]
  port :between => [:high, :bin]
  port [:high, :diff] => :dh
  port [:high, :bout] => :c
  port [:high, :overflow] => :v

  behavior do
    zero <= lit(0, width: 1)
    al <= a[7..0]
    ah <= a[15..8]
    bl <= b[7..0]
    bh <= b[15..8]
    diff <= cat(dh, dl)
    z <= (dl == lit(0, width: 8)) & (dh == lit(0, width: 8))
  end
end

unit = WideSub.new
values = [0, 1, 0x00ff, 0x0100, 0x0101, 0x7fff, 0x8000, 0xff00, 0xffff]
values.each do |a|
  values.each do |b|
    exact = signed(a, 16) - signed(b, 16)
    drive(unit, a: a, b: b)
    check(unit, diff: (a - b) % 65536, c: a < b ? 1 : 0,
          v: overflow(exact, 16), z: a == b ? 1 : 0)
  end
end
puts 'ok'
