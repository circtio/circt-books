require_relative '02_desk'
require_relative '02_scan'
require_relative '17_memories'
require_relative '23_screen'

# The screen with both of its memories. The registers are pins.
class Stage < CIRCT::Component
  input :clk
  input :rst
  registers = %i[control scy scx wy wx bgp obp0 obp1]
  registers.each { |register| input register, width: 8 }
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  wire :on
  wire :zero
  wire :box, width: 13
  wire :data, width: 8
  wire :pair, width: 7
  wire :first, width: 8
  wire :other, width: 8
  wire :tick, width: 9
  wire :line, width: 8
  wire :last
  instance :scan, Scan
  instance :screen, Screen
  instance :video, VideoRam
  instance :even, HalfOam
  instance :odd, HalfOam
  port :clk => %i[scan screen video even odd].map { |part| [part, :clk] }
  port :rst => [[:scan, :rst], [:screen, :rst]]
  port :on => [:scan, :on]
  %i[tick line last].each do |name|
    port [:scan, name] => name
    port name => [:screen, name]
  end
  registers.each { |register| port register => [:screen, register] }
  port [:screen, :box] => :box
  port :box => [:video, :addr]
  port [:video, :dout] => :data
  port :data => [:screen, :data]
  port [:screen, :pair] => :pair
  port :pair => [[:even, :addr], [:odd, :addr]]
  port [:even, :dout] => :first
  port [:odd, :dout] => :other
  port :first => [:screen, :first]
  port :other => [:screen, :other]
  port :zero => [[:video, :we], [:even, :we], [:odd, :we]]
  %i[dot shift latch top].each { |out| port [:screen, out] => out }
  behavior do
    on <= 1
    zero <= 0
  end
end

# Objects are given as [x, y, tile, looks], with 0, 0 in the corner of
# the glass. In the memory, x is 8 more and y is 16 more.
def object_memories(objects)
  bytes = objects.flat_map { |x, y, tile, looks| [y + 16, x + 8, tile, looks] }
  bytes = bytes.map { |byte| byte % 256 } + [0] * (160 - bytes.length)
  {even__bytes: bytes.each_slice(2).map(&:first),
   odd__bytes: bytes.each_slice(2).map(&:last)}
end
