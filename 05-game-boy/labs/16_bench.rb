require_relative '19_cpu'
require_relative '../../03-mos-6502/labs/08_fast'

# Run a program on the processor alone, with one tick per cycle, and
# note what happens on its wires.
class Bench
  attr_reader :memory, :log, :at_fetch

  def initialize(s, memory)
    @s = s
    @memory = memory
    @log = []
    {enable: 1, irq: 0, vector: 0, wake: 0}.each { |name, value| s.poke(name, value) }
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
  end

  # A, F, B, C, D, E, H, L and SP
  def registers
    all = @s.peek(:regs)
    8.times.map { |i| (all >> (56 - 8 * i)) & 255 } + [@s.peek(:sp_out)]
  end

  def pc = @s.peek(:pc_out)

  def cycle
    box = @s.peek(:addr_out)
    if @s.peek(:wr) == 1
      row = ['W', box, @s.peek(:data_out)]
      @memory[box] = row[2]
    elsif @s.peek(:rd) == 1
      row = ['R', box, @memory[box]]
      @s.poke(:data_in, row[2]).evaluate
    else
      row = ['-']
    end
    @log << row
    @s.step(:clk).evaluate
  end

  # Do one instruction. Its last answer is written while the next one
  # is being fetched, so we look at the registers after that.
  def step
    cycle
    @at_fetch = registers
    cycle until @s.peek(:sync) == 1
  end
end
