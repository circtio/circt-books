require_relative 'memory'

class Socket < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Sequential
  input :sample
  input :mem_clk
  instance :board, Apple::Apple2
  instance :card, MemoryCard
  wire :returned, width: 8
  wire :raw, width: 8
  port [:card, :ram_do] => :raw
  sequential clock: :sample, reset_values: { returned: 0 } do
    returned <= raw
  end
  port :returned => [:board, :ram_do]
  port :mem_clk => [:card, :clk]

  Apple::Apple2._port_defs.each do |pin|
    name = pin[:name]
    next if name == :ram_do
    if pin[:direction] == :in
      input name, width: pin[:width]
      port name => [:board, name]
    else
      output name, width: pin[:width]
      port [:board, name] => name
    end
  end
  port :ram_addr => [:card, :addr]
  port :ram_we => [:card, :we]
  port :d => [:card, :d]

  def start(code)
    cache_combinational_behavior!(static_expressions: true)
    install(code)
    drive(self, clk_14m: 0, sample: 0, mem_clk: 0, flash_clk: 0,
          reset: 1, pause: 0, pd: 0, ps2_clk: 1, ps2_data: 1, gameport: 0)
  end

  def cycle(tick)
    set_input(:reset, 0) if tick == 15
    drive(self, clk_14m: 0)
    pulse(self, :sample)
    drive(self, clk_14m: 1)
    yield self if block_given?
    pulse(self, :mem_clk)
  end

  def install(code)
    @card.set_vector(0x0200)
    @card.load(code, 0x0200)
  end

  def cell(address)
    @card.cell(address)
  end
end

if __FILE__ == $PROGRAM_NAME
  socket = Socket.new('computer')
  socket.start([0xa9, 0xc1, 0x8d, 0x00, 0x04, 0x4c, 5, 2])
  1.upto(180) do |tick|
    socket.cycle(tick)
    if [17, 31, 45].include?(tick)
      puts format('%d %04X', tick, socket.get_output(:ram_addr))
    end
  end
  puts format('Text cell = %02X', socket.cell(0x0400))
  raise 'card' unless socket.cell(0x0400) == 0xc1
end
