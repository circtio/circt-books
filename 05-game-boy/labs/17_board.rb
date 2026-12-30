require_relative '02_scan'
require_relative '07_screen'
require_relative '17_boot'
require_relative '17_cartridge'
require_relative '15_cpu'
require_relative '17_memories'
require_relative '17_video'

class GameBoy < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  # To the panel
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  # To the cartridge
  output :bus, width: 16
  output :bus_we
  output :from_cpu, width: 8
  input :from_cart, width: 8

  # Four ticks make a cycle. The last one is for writing.
  wire :quarter, width: 2
  wire :last_quarter

  instance :cpu, SM83
  wire :cpu_addr_out, width: 16
  wire :cpu_wr
  wire :cpu_data, width: 8
  wire :cpu_we
  wire :none
  wire :none3, width: 3
  port [:cpu, :addr_out] => :cpu_addr_out
  port [:cpu, :wr] => :cpu_wr
  port [:cpu, :data_out] => :from_cpu
  port :cpu_data => [:cpu, :data_in]
  port :last_quarter => [:cpu, :enable]
  port :none => [[:cpu, :irq], [:cpu, :wake]]
  port :none3 => [:cpu, :vector]

  # The memories
  instance :boot, BootRom
  instance :work, WorkRam
  instance :video, VideoRam
  instance :high, HighRam
  {boot: 8, work: 13, video: 13, high: 7}.each do |name, bits|
    wire :"#{name}_box", width: bits
    wire :"from_#{name}", width: 8
    port :clk => [name, :clk]
    port :"#{name}_box" => [name, :addr]
    port [name, :dout] => :"from_#{name}"
    next if name == :boot

    wire :"#{name}_we"
    port :"#{name}_we" => [name, :we]
    port :from_cpu => [name, :din]
  end

  # The picture
  instance :scan, Scan
  instance :screen, Screen
  instance :video_regs, VideoRegisters
  {clk: :clk, rst: :rst}.each do |from, to|
    port from => %i[cpu scan screen video_regs].map { |part| [part, to] }
  end
  wire :lit_up
  port :lit_up => [:scan, :on]
  {tick: 9, line: 8, last: 1}.each do |name, width|
    wire name, width: width
    port [:scan, name] => name
    port name => [:screen, name]
  end
  %i[control scy scx wy wx bgp].each do |name|
    wire name, width: 8
    port [:video_regs, name] => name
    port name => [:screen, name]
  end
  wire :low, width: 8
  wire :io_we
  wire :video_regs_says, width: 8
  port :low => [:video_regs, :addr]
  port :io_we => [:video_regs, :we]
  port :from_cpu => [:video_regs, :din]
  port :line => [:video_regs, :line]
  port [:video_regs, :dout] => :video_regs_says
  wire :screen_box, width: 13
  wire :drawing
  port [:screen, :drawing] => :drawing
  port [:screen, :box] => :screen_box
  port :from_video => [:screen, :data]
  %i[dot shift latch top].each { |name| port [:screen, name] => name }

  wire :booting

  behavior do
    none <= 0
    none3 <= 0
    last_quarter <= (quarter == 3)
    lit_up <= control[7]
    cpu_we <= cpu_wr & last_quarter
    low <= cpu_addr_out[7..0]
    page = cpu_addr_out[15..8]
    io_we <= cpu_we & (page == 0xff)

    # The bus
    bus <= cpu_addr_out
    outside = local(:outside, page < 0xfe, width: 1)
    writes = cpu_we & outside
    bus_we <= writes
    in_video = local(:in_video, bus[15..13] == 4, width: 1)
    in_work = local(:in_work, bus[15..14] == 3, width: 1)
    boot_box <= bus[7..0]
    work_box <= bus[12..0]
    work_we <= writes & in_work
    video_box <= mux(drawing, screen_box, bus[12..0])
    video_we <= writes & in_video & ~drawing
    on_boot = booting & (bus[15..8] == 0)
    on_bus = local(:on_bus, mux(on_boot, from_boot,
                   mux(in_video, from_video | drawing.replicate(8),
                   mux(in_work, from_work, from_cart))), width: 8)

    # 127 boxes beside the devices
    in_high = local(:in_high, (page == 0xff) & low[7], width: 1)
    high_box <= low[6..0]
    high_we <= cpu_we & in_high
    cpu_data <= mux(outside, on_bus, mux(in_high, from_high, video_regs_says))
  end

  sequential clock: :clk, reset: :rst, reset_values: {quarter: 0, booting: 1} do
    quarter <= quarter + 1
    booting <= booting & ~(io_we & (low == 0x50) & from_cpu[0])
  end
end

# The console with a cartridge in it
class Console < CIRCT::Component
  input :clk
  input :rst
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  instance :boy, GameBoy
  instance :cart, Cartridge
  wire :bus, width: 16
  wire :bus_we
  wire :from_cpu, width: 8
  wire :from_cart, width: 8
  port :clk => [[:boy, :clk], [:cart, :clk]]
  port :rst => [[:boy, :rst], [:cart, :rst]]
  %i[dot shift latch top].each { |name| port [:boy, name] => name }
  port [:boy, :bus] => :bus
  port [:boy, :bus_we] => :bus_we
  port [:boy, :from_cpu] => :from_cpu
  port :bus => [:cart, :addr]
  port :bus_we => [:cart, :we]
  port :from_cpu => [:cart, :din]
  port [:cart, :dout] => :from_cart
  port :from_cart => [:boy, :from_cart]
end
