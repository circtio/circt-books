require_relative '04_signed'

class ByteAdder < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :cin
  output :sum, width: 8
  output :cout
  output :carries, width: 8

  8.times do |i|
    stage = :"f#{i}"
    instance stage, H::FullAdder
    wire :"a#{i}"
    wire :"b#{i}"
    wire :"s#{i}"
    wire :"c#{i + 1}"
    port :"a#{i}" => [stage, :a]
    port :"b#{i}" => [stage, :b]
    port (i.zero? ? :cin : :"c#{i}") => [stage, :cin]
    port [stage, :sum] => :"s#{i}"
    port [stage, :cout] => :"c#{i + 1}"
  end
  behavior do
    8.times do |i|
      public_send(:"a#{i}") <= a[i]
      public_send(:"b#{i}") <= b[i]
    end
    sum <= cat(s7, s6, s5, s4, s3, s2, s1, s0)
    carries <= cat(c8, c7, c6, c5, c4, c3, c2, c1)
    cout <= c8
  end
end

if $PROGRAM_NAME == __FILE__
  chain = ByteAdder.new('chain')
  lib = H::RippleCarryAdder.new(width: 8)
  values = [0, 1, 0x11, 0x19, 0x7f, 0x80, 0xf8, 0xfe, 0xff]
  values.product(values, [0, 1]).each do |a, b, c|
    expected = a + b + c
    [chain, lib].each do |unit|
      drive(unit, a: a, b: b, cin: c)
      check(unit, sum: expected % 256, cout: expected / 256)
    end
    exact = signed(a, 8) + signed(b, 8) + c
    check(lib, overflow: (-128..127).cover?(exact) ? 0 : 1)
    flags = 8.times.sum do |i|
      mask = (1 << (i + 1)) - 1
      ((a & mask) + (b & mask) + c > mask ? 1 : 0) << i
    end
    check(chain, carries: flags)
  end
  [[0xf8, 0x19], [0x11, 0x19], [0xff, 1]].each do |a, b|
    drive(chain, a: a, b: b, cin: 0)
    printf "%02X+%02X = %02X  C8..C1 %08b\n", a, b, *read(chain, :sum, :carries)
  end
end
