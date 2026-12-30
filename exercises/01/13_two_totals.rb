require_relative '../../labs/01/13_checksum'

class TwoTotals < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  input :take
  input :byte, width: 8
  output :first, width: 8
  output :second, width: 8

  sequential clock: :clk, reset: :rst, reset_values: {first: 0, second: 0} do
    new_first = first + byte
    first <= mux(take, new_first[7..0], first)
    second <= mux(take, (second + new_first[7..0])[7..0], second)
  end
end

[[0xf8, 0x19, 0x19], [0x19, 0xf8, 0x19]].each do |bytes|
  unit = TwoTotals.new
  edge(unit, rst: 1, take: 0, byte: 0)
  a = 0
  b = 0
  bytes.each do |byte|
    edge(unit, rst: 0, take: 1, byte: byte)
    a = (a + byte) % 256
    b = (b + a) % 256
    check(unit, first: a, second: b)
  end
  printf "%02X %02X\n", a, b
end
