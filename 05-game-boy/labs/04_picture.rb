require_relative '02_desk'
require_relative '02_scan'
require_relative '17_memories'

# A screen, its memory and the counters. The registers that the screen
# has are pins, so that Ruby can set them.
def picture_machine(name, screen)
  registers = screen._ports.select { |p| p.direction == :in && p.width == 8 }
  registers = registers.map(&:name) - %i[line data]
  type = Class.new(CIRCT::Component) do
    input :clk
    input :rst
    registers.each { |register| input register, width: 8 }
    output :dot, width: 2
    output :shift
    output :latch
    output :top
    wire :on
    wire :zero
    wire :box, width: 13
    wire :data, width: 8
    wire :tick, width: 9
    wire :line, width: 8
    wire :last
    instance :scan, Scan
    instance :screen, screen
    instance :video, VideoRam
    port :clk => [[:scan, :clk], [:screen, :clk], [:video, :clk]]
    port :rst => [[:scan, :rst], [:screen, :rst]]
    port :on => [:scan, :on]
    port [:scan, :tick] => :tick
    port [:scan, :line] => :line
    port [:scan, :last] => :last
    port :tick => [:screen, :tick]
    port :line => [:screen, :line]
    registers.each { |register| port register => [:screen, register] }
    port [:screen, :box] => :box
    port :box => [:video, :addr]
    port :zero => [:video, :we]
    port :data => [:screen, :data]
    port [:video, :dout] => :data
    %i[dot shift latch top].each { |out| port [:screen, out] => out }
    behavior do
      on <= 1
      zero <= 0
    end
  end
  Object.const_set(name, type)
end
