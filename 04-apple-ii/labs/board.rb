require_relative 'pins'

class AppleBench
  attr_reader :board, :memory, :tick, :low_address

  def initialize(bytes, origin: 0x0200, vector: origin)
    raise 'program outside RAM' unless origin >= 0 && origin + bytes.size <= 0xc000
    @memory = Array.new(65_536, 0)
    @memory[origin, bytes.size] = bytes
    @memory[0xfffc, 2] = [vector & 255, vector >> 8]
    @tick = 0
    @board = Apple::Apple2.new('apple')
    @board.cache_combinational_behavior!(static_expressions: true)
    drive(@board, clk_14m: 0, flash_clk: 0, reset: 1, pause: 0,
          ram_do: 0, pd: 0, ps2_clk: 1, ps2_data: 1, gameport: 0)
  end

  def cycle
    @tick += 1
    @board.set_input(:reset, 0) if @tick == 15
    drive(@board, clk_14m: 0)
    @low_address = @board.get_output(:ram_addr)
    drive(@board, ram_do: @memory[@low_address])
    drive(@board, clk_14m: 1)
    addr, we, data = outs(@board, :ram_addr, :ram_we, :d)
    @memory[addr] = data if we == 1 && addr < 0xc000
  end

  def run(ticks)
    ticks.times do
      cycle
      yield @tick, @board if block_given?
    end
    self
  end
end

if __FILE__ == $PROGRAM_NAME
  lab = AppleBench.new([0xa9, 0xc1, 0x8d, 0x00, 0x04, 0x4c, 5, 2])
  trace = []
  lab.run(180) do |tick, board|
    if [17, 31, 45].include?(tick)
      addr = board.get_output(:ram_addr)
      trace << addr
      puts format('%d %04X %02X', tick, addr, lab.memory.fetch(addr))
    end
  end
  raise 'vector path' unless trace == [0xfffc, 0xfffd, 0x0200]
  raise 'store' unless lab.memory[0x0400] == 0xc1
end
