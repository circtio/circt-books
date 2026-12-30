require_relative 'native'
require_relative 'image'

class CompiledBus
  attr_reader :mem

  def initialize(sim)
    @sim = sim
    %w[rdy irq nmi].each { |n| @sim.poke(n, 1) }
    %w[pc a x y sp].each { |r| @sim.poke("ext_#{r}_load_en", 0) }
  end

  def get_output(name)
    @sim.peek(name.to_s)
  end

  def tick
    addr = get_output(:addr)
    if get_output(:rw).zero? && addr < 0x8000
      @mem[addr] = get_output(:data_out)
    end
    @sim.poke('data_in', @mem.fetch(addr))
    @sim.evaluate
    @sim.poke('clk', 1)
    @sim.tick
    @sim.poke('clk', 0)
    @sim.evaluate
  end

  def start(bytes)
    @mem = Array.new(65_536, 0)
    @mem[START, bytes.length] = bytes
    @mem[0xfffc, 2] = [START & 255, START >> 8]
    yield @mem if block_given?
    @sim.poke('rst', 1)
    @sim.poke('clk', 0)
    @sim.evaluate
    tick
    @sim.poke('rst', 0)
    5.times { tick }
    @sim.poke('ext_pc_load_data', @mem[0xfffc] | (@mem[0xfffd] << 8))
    @sim.poke('ext_pc_load_en', 1)
    tick
    @sim.poke('ext_pc_load_en', 0)
    @sim.evaluate
    raise unless sample(self, :sync, :reg_pc) == [1, START]
  end
end

if __FILE__ == $PROGRAM_NAME
  compiled(MOS::CPU) do |sim|
    bus = CompiledBus.new(sim)
    bus.start(IMAGE) { |m| m[DATA_BASE, VALUES.size] = VALUES }
    100.times do
      break if bus.get_output(:halted) == 1
      bus.tick
    end
    raise unless sample(bus, :halted, :cycle_count) == [1, 98]
    raise unless bus.mem[0x40] == 42
    puts 'Compiled CPU, sum 2A in 92 clocks'
  end
end
