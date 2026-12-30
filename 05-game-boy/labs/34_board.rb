require_relative '02_scan'
require_relative '17_boot'
require_relative '17_memories'
require_relative '18_cartridge'
require_relative '19_cpu'
require_relative '19_interrupts'
require_relative '20_video'
require_relative '21_buttons'
require_relative '24_dma'
require_relative '25_timer'
require_relative '26_link'
require_relative '29_sound'
require_relative '33_palettes'
require_relative '33_screen'
require_relative '34_carrier'

ram(:LargeRam, 32_768)

class GameBoy < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :keys, width: 8
  # To the panel
  output :dot, width: 15
  output :shift
  output :latch
  output :top
  # To the cartridge
  output :bus, width: 16
  output :bus_we
  output :from_cpu, width: 8
  input :from_cart, width: 8
  # The cable
  input :link_in
  output :link_out
  input :link_clock_in
  output :link_clock_out
  # The loudspeakers
  output :left, width: 9
  output :right, width: 9

  # Four ticks make a cycle, or only two. The last one is for writing.
  wire :quarter, width: 2
  wire :last_quarter
  wire :fast
  wire :wants_change
  wire :changes
  wire :changed
  wire :cpu_moves
  wire :cpu_wakes

  instance :cpu, SM83
  {addr_out: 16, wr: 1, served: 1, stopped: 1}.each do |name, width|
    wire :"cpu_#{name}", width: width
    port [:cpu, name] => :"cpu_#{name}"
  end
  wire :cpu_data, width: 8
  wire :irq
  wire :vector, width: 3
  wire :pressed
  port [:cpu, :data_out] => :from_cpu
  port :cpu_data => [:cpu, :data_in]
  port :cpu_moves => [:cpu, :enable]
  port :irq => [:cpu, :irq]
  port :vector => [:cpu, :vector]
  port :cpu_wakes => [:cpu, :wake]

  # The memories
  instance :boot, BootRom
  instance :work, LargeRam
  instance :video, VideoRam
  instance :video_two, VideoRam
  instance :high, HighRam
  instance :oam_even, HalfOam
  instance :oam_odd, HalfOam
  {boot: 8, work: 15, video: 13, video_two: 13, high: 7, oam_even: 7,
   oam_odd: 7}.each do |name, bits|
    wire :"#{name}_box", width: bits
    wire :"from_#{name}", width: 8
    port :clk => [name, :clk]
    port :"#{name}_box" => [name, :addr]
    port [name, :dout] => :"from_#{name}"
    next if name == :boot

    wire :"#{name}_we"
    port :"#{name}_we" => [name, :we]
  end
  wire :oam_in, width: 8
  port :from_cpu => [[:work, :din], [:high, :din]]
  wire :video_in, width: 8
  port :video_in => [[:video, :din], [:video_two, :din]]
  port :oam_in => [[:oam_even, :din], [:oam_odd, :din]]

  # The devices: each of them says FF if it isn't meant.
  wire :low, width: 8
  wire :io_we
  {video_regs: VideoRegisters, buttons: Buttons, copier: ObjectCopy,
   timer: Timer, link: Link, sound: Sound, palettes: Palettes,
   carrier: Carrier}.each do |name, type|
    instance name, type
    wire :"#{name}_says", width: 8
    port [name, :dout] => :"#{name}_says"
    port :low => [name, :addr]
    port :io_we => [name, :we]
    port :from_cpu => [name, :din]
    port :clk => [name, :clk]
    port :rst => [name, :rst]
  end
  port :last_quarter => [[:copier, :enable], [:timer, :enable], [:link, :enable]]
  port :keys => [:buttons, :keys]
  port [:buttons, :pressed] => :pressed
  wire :copying
  wire :copy_from, width: 16
  port [:copier, :copying] => :copying
  port [:copier, :from] => :copy_from
  wire :carrying
  wire :carry_from, width: 16
  wire :carry_to, width: 13
  wire :carry_puts
  wire :rests
  port [:carrier, :carrying] => :carrying
  port [:carrier, :from] => :carry_from
  port [:carrier, :to] => :carry_to
  port [:carrier, :puts] => :carry_puts
  port :last_quarter => [:carrier, :pause]
  port :rests => [:carrier, :rests]
  port :link_in => [:link, :data_in]
  port :link_clock_in => [:link, :clock_in]
  port [:link, :data_out] => :link_out
  port [:link, :clock_out] => :link_clock_out

  wire :time, width: 16
  wire :slow
  port [:timer, :time] => :time
  port :slow => [:sound, :slow]
  port [:sound, :left] => :left
  port [:sound, :right] => :right

  # Interrupts
  instance :interrupts, Interrupts
  wire :events, width: 5
  wire :interrupts_say, width: 8
  wire :cpu_we
  port :cpu_addr_out => [:interrupts, :addr]
  port :cpu_we => [:interrupts, :we]
  port :from_cpu => [:interrupts, :din]
  port :events => [:interrupts, :events]
  port :cpu_served => [:interrupts, :served]
  port [:interrupts, :dout] => :interrupts_say
  port [:interrupts, :irq] => :irq
  port [:interrupts, :vector] => :vector
  {picture_done: :video_regs, line_event: :video_regs, full: :timer,
   ready: :link}.each do |name, from|
    wire name
    port [from, name] => name
  end

  # The picture
  instance :scan, Scan
  instance :screen, Screen
  port :clk => [[:cpu, :clk], [:interrupts, :clk], [:scan, :clk], [:screen, :clk]]
  port :rst => [[:cpu, :rst], [:interrupts, :rst], [:scan, :rst], [:screen, :rst]]
  wire :lit_up
  port :lit_up => [:scan, :on]
  {tick: 9, line: 8, last: 1}.each do |name, width|
    wire name, width: width
    port [:scan, name] => name
    port name => [:screen, name]
  end
  %i[control scy scx wy wx].each do |name|
    wire name, width: 8
    port [:video_regs, name] => name
    port name => [:screen, name]
  end
  wire :mode, width: 2
  wire :screen_box, width: 13
  wire :screen_pair, width: 7
  port [:video_regs, :mode] => :mode
  wire :drawing
  port [:screen, :drawing] => :drawing
  port :drawing => [:video_regs, :drawing]
  port :tick => [:video_regs, :tick]
  port :line => [:video_regs, :line]
  port [:screen, :box] => :screen_box
  port [:screen, :pair] => :screen_pair
  port :from_video => [:screen, :data]
  port :from_video_two => [:screen, :data_two]
  wire :paint, width: 6
  port [:screen, :paint] => :paint
  port :paint => [:palettes, :paint]
  port [:palettes, :color] => :dot
  port :from_oam_even => [:screen, :first]
  port :from_oam_odd => [:screen, :other]
  %i[shift latch top].each { |name| port [:screen, name] => name }

  wire :booting
  wire :video_bank
  wire :work_bank, width: 3

  behavior do
    last_quarter <= mux(fast, quarter[0], quarter == 3)
    cpu_moves <= last_quarter & ~carrying
    changes <= cpu_stopped & wants_change & last_quarter
    cpu_wakes <= pressed | changed
    rests <= (mode == 0) & control[7]
    lit_up <= control[7]
    slow <= mux(fast, time[13], time[12])
    cpu_we <= cpu_wr & cpu_moves
    low <= cpu_addr_out[7..0]
    page = cpu_addr_out[15..8]
    io_we <= cpu_we & (page == 0xff)
    events <= cat(pressed, ready, full, line_event, picture_done)

    # The bus. While objects are copied it belongs to the copier, and
    # while a block is carried it belongs to the carrier.
    bus <= mux(carrying, carry_from, mux(copying, copy_from, cpu_addr_out))
    outside = local(:outside, page < 0xfe, width: 1)
    writes = cpu_we & outside & ~copying & ~carrying
    bus_we <= writes
    in_video = local(:in_video, bus[15..13] == 4, width: 1)
    in_work = local(:in_work, bus[15..14] == 3, width: 1)
    boot_box <= bus[7..0]
    work_page = mux(bus[12], mux(work_bank == 0, lit(1, width: 3), work_bank),
                    lit(0, width: 3))
    work_box <= cat(work_page, bus[11..0])
    work_we <= writes & in_work
    mine = mux(carrying, carry_to, bus[12..0])
    video_box <= mux(drawing, screen_box, mine)
    video_two_box <= mux(drawing, screen_box, mine)
    video_puts = ((writes & in_video) | carry_puts) & ~drawing
    video_we <= video_puts & ~video_bank
    video_two_we <= video_puts & video_bank
    seen = mux(video_bank, from_video_two, from_video)
    on_boot = booting & (bus[15..8] == 0)
    on_bus = local(:on_bus, mux(on_boot, from_boot,
                   mux(in_video, seen | drawing.replicate(8),
                   mux(in_work, from_work, from_cart))), width: 8)

    video_in <= mux(carrying, on_bus, from_cpu)

    # The memory of the objects
    busy = local(:busy, mode[1], width: 1)
    in_oam = page == 0xfe
    cpu_oam = cpu_we & in_oam & ~busy & (low < 160)
    place = mux(copying, copy_from[7..0], low)
    oam_even_box <= mux(copying | ~busy, place[7..1], screen_pair)
    oam_odd_box <= mux(copying | ~busy, place[7..1], screen_pair)
    oam_we = local(:oam_we, mux(copying, last_quarter, cpu_oam), width: 1)
    oam_even_we <= oam_we & ~place[0]
    oam_odd_we <= oam_we & place[0]
    oam_in <= mux(copying, on_bus, from_cpu)
    from_oam = mux(busy | copying | (low >= 160), lit(0xff, width: 8),
                   mux(low[0], from_oam_odd, from_oam_even))

    # 127 boxes beside the devices
    in_high = local(:in_high, (page == 0xff) & low[7], width: 1)
    high_box <= low[6..0]
    high_we <= cpu_we & in_high
    banks_say = mux(low == 0x4f, cat(lit(127, width: 7), video_bank),
                mux(low == 0x70, cat(lit(31, width: 5), work_bank),
                mux(low == 0x4d, cat(fast, lit(63, width: 6), wants_change),
                    lit(0xff, width: 8))))
    devices = video_regs_says & buttons_says & copier_says & timer_says &
              link_says & sound_says & palettes_says &
              carrier_says & banks_say
    cpu_data <= mux(outside, on_bus, mux(in_oam, from_oam,
                mux((cpu_addr_out == 0xffff) | (cpu_addr_out == 0xff0f),
                    interrupts_say,
                mux(in_high, from_high, devices))))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    quarter: 0, booting: 1, video_bank: 0, work_bank: 0,
    fast: 0, wants_change: 0, changed: 0
  } do
    quarter <= mux(changes, lit(0, width: 2), quarter + 1)
    fast <= fast ^ changes
    changed <= changes | (changed & ~cpu_moves)
    wants_change <= mux(io_we & (low == 0x4d), from_cpu[0],
                        wants_change & ~changes)
    video_bank <= mux(io_we & (low == 0x4f), from_cpu[0], video_bank)
    work_bank <= mux(io_we & (low == 0x70), from_cpu[2..0], work_bank)
    booting <= booting & ~(io_we & (low == 0x50) & from_cpu[0])
  end
end

# The console with a cartridge in it
class Console < CIRCT::Component
  input :clk
  input :rst
  input :keys, width: 8
  output :dot, width: 15
  output :shift
  output :latch
  output :top
  output :left, width: 9
  output :right, width: 9
  instance :boy, GameBoy
  instance :cart, Cartridge
  wire :bus, width: 16
  wire :bus_we
  wire :from_cpu, width: 8
  wire :from_cart, width: 8
  wire :nothing
  port :clk => [[:boy, :clk], [:cart, :clk]]
  port :rst => [[:boy, :rst], [:cart, :rst]]
  port :keys => [:boy, :keys]
  %i[dot shift latch top left right].each { |name| port [:boy, name] => name }
  port [:boy, :bus] => :bus
  port [:boy, :bus_we] => :bus_we
  port [:boy, :from_cpu] => :from_cpu
  port :bus => [:cart, :addr]
  port :bus_we => [:cart, :we]
  port :from_cpu => [:cart, :din]
  port [:cart, :dout] => :from_cart
  port :from_cart => [:boy, :from_cart]
  port :nothing => [[:boy, :link_in], [:boy, :link_clock_in]]
  behavior { nothing <= 1 }
end
