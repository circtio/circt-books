require_relative '08_fast'
require_relative '03_sum'

# Run a program on a CPU6502 in the second simulator, and note what
# happens on the wires and in the registers in every cycle.
class Bench
  attr_reader :memory, :log

  REGISTERS = %i[a_out x_out y_out s_out p_out]

  def initialize(s, memory, pins = {})
    @s = s
    @memory = memory
    @log = []
    pins.each { |name, value| s.poke(name, value) }
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
  end

  def cycle
    address = @s.peek(:addr)
    if @s.peek(:rw) == 0
      row = ['W', address, @s.peek(:data_out)]
      @memory[address] = row[2]
    else
      row = ['R', address, @memory[address]]
      @s.poke(:data_in, row[2]).evaluate
    end
    @log << row
    @s.step(:clk).evaluate
    row
  end

  def sync?
    @s.peek(:sync) == 1
  end

  # Go on to the beginning of the next instruction
  def step
    cycle
    cycle until sync?
  end

  def registers
    REGISTERS.map { |name| @s.peek(name) }
  end

  def pc
    @s.peek(:pc_out)
  end
end
