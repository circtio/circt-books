require_relative '../../labs/01/12_clock'

class BigMemory < CIRCT::Component
  input :clk
  input :we
  input :addr, width: 10
  input :din, width: 8
  output :dout, width: 8
  wire :slot, width: 8
  wire :which, width: 2

  instance :choose, H::Decoder2to4
  instance :pick, H::Mux4, width: 8
  port :which => [[:choose, :a], [:pick, :sel]]
  port :we => [:choose, :en]
  [[:ram0, :y0, :a], [:ram1, :y1, :b], [:ram2, :y2, :c],
   [:ram3, :y3, :d]].each do |ram, enable, input|
    instance ram, H::RAM
    port :clk => [ram, :clk]
    port :slot => [ram, :addr]
    port :din => [ram, :din]
    port [:choose, enable] => [ram, :we]
    port [ram, :dout] => [:pick, input]
  end
  port [:pick, :y] => :dout

  behavior do
    slot <= addr[7..0]
    which <= addr[9..8]
  end
end

unit = BigMemory.new
places = [0, 1, 2, 4, 8, 16, 32, 64, 128, 256, 512, 255, 511, 767, 1023]
places.each_with_index do |place, i|
  edge(unit, we: 1, addr: place, din: 100 + i)
end
edge(unit, we: 0, din: 0)
places.each_with_index do |place, i|
  drive(unit, addr: place)
  check(unit, dout: 100 + i)
end
puts 'ok'
