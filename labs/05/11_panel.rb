require_relative '02_pins'

class Scanout < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :reset
  input :dot
  input :cpu
  input :color
  input :reg_select
  input :oam_select
  input :wr
  input :addr, width: 8
  input :byte, width: 8
  input :index, width: 13
  input :bank
  input :load
  input :dma_data, width: 8
  wire :enable0
  wire :enable1
  wire :data0, width: 8
  wire :data1, width: 8
  output :request, width: 13

  instance :ppu, GB::Video, reset_lcdc: 0
  port :clk => [:ppu, :clk]
  port :reset => [:ppu, :reset]
  port :dot => [:ppu, :ce]
  port :cpu => [:ppu, :ce_cpu]
  port :color => [[:ppu, :is_gbc], [:ppu, :isGBC_mode]]
  port :reg_select => [:ppu, :cpu_sel_reg]
  port :oam_select => [:ppu, :cpu_sel_oam]
  port :wr => [:ppu, :cpu_wr]
  port :addr => [:ppu, :cpu_addr]
  port :byte => [:ppu, :cpu_di]
  port :dma_data => [:ppu, :dma_data]
  port [:ppu, :vram_addr] => :request
  port :data0 => [:ppu, :vram_data]
  port :data1 => [:ppu, :vram1_data]

  { mode: 2, lcd_clkena: 1, lcd_data_gb: 2, lcd_data: 15, cpu_do: 8,
    vram_cpu_allow: 1, oam_cpu_allow: 1, irq: 1, vblank_irq: 1,
    dma_rd: 1, dma_addr: 16 }.each do |pin, bits|
    output pin, width: bits
    port [:ppu, pin] => pin
  end

  [:bank0, :bank1].each_with_index do |ram, i|
    instance ram, GB::DPRAM, addr_width: 13
    port :clk => [[ram, :clock_a], [ram, :clock_b]]
    port :index => [ram, :address_a]
    port :byte => [ram, :data_a]
    port :"enable#{i}" => [ram, :wren_a]
    port :request => [ram, :address_b]
    port [ram, :q_b] => :"data#{i}"
  end

  behavior do
    enable0 <= load & ~bank
    enable1 <= load & bank
  end
end

def panel(color: 0)
  screen = wire_up(Scanout, reset: 1, color: color, cpu: 1)
  edge(screen)
  drive(screen, reset: 0)
  register(screen, 0x40, 0)
  screen
end

def register(screen, address, value)
  edge(screen, reg_select: 1, wr: 1, addr: address, byte: value)
  drive(screen, reg_select: 0, wr: 0)
end

def preload(screen, start, bytes, bank: 0)
  bytes.each_with_index do |b, i|
    edge(screen, load: 1, index: start + i, bank: bank, byte: b)
  end
  drive(screen, load: 0)
end

def scan(screen, duration, &sample)
  duration.times do |d|
    edge(screen, dot: 1) { sample.call(d) if sample }
  end
  drive(screen, dot: 0)
end

if $PROGRAM_NAME == __FILE__
  ppu = panel
  preload(ppu, 0, [0x55, 0x33])
  register(ppu, 0x47, 0xe4)
  register(ppu, 0x40, 0x91)
  addresses, pixels, changes = {}, {}, {}
  previous = nil
  scan(ppu, 454) do |dot|
    addresses[dot] = ppu.get_output(:request)
    flags = read(ppu, :mode, :vram_cpu_allow, :oam_cpu_allow)
    changes[dot] = flags if flags != previous
    previous = flags
    valid, shade = read(ppu, :lcd_clkena, :lcd_data_gb)
    pixels[dot] = shade if valid == 1
  end
  raise 'address' unless addresses.values_at(84, 86, 88, 90) ==
                         [0x1800, 0, 1, 0x1801]
  raise 'timing' unless pixels.keys == (92...252).to_a
  raise 'shades' unless pixels.values == [0, 1, 2, 3] * 40
  puts changes.inspect
  puts '160 pixels, first eight ' + pixels.values.first(8).join
end
