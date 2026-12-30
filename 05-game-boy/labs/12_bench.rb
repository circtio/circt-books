require_relative '12_cpu'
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

  # Where the next instruction is, when `sync` is 1
  def pc = @s.peek(:addr_out)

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

# Run a program and print every cycle, with the registers behind it
def show_run(program, steps, registers: 'A F B C D E H L')
  bytes = asm(program, size: 65_536)
  with_simulator(SM83) do |s|
    bench = Bench.new(s, bytes)
    puts "instruction   bus               #{registers.split.map { |r| r.ljust(3) }.join}SP"
    steps.times do
      first = bench.log.length
      code = bytes[bench.pc]
      name = code == 0xcb ? CB_NAMES[bytes[bench.pc + 1]] : NAMES[code]
      bench.step
      bench.log.drop(first).each_with_index do |(way, box, byte), i|
        bus = way == '-' ? '-' : format('%s %04X %02X', way, box, byte)
        seen = i == 0 ? registers_as_text(bench.at_fetch, registers) : ''
        puts format('%-13s %-17s %s', i == 0 ? name : '', bus, seen).rstrip
      end
    end
    yield bench if block_given?
  end
end

def registers_as_text(values, wanted)
  places = 'A F B C D E H L'.split
  wanted.split.map { |r| format('%02X ', values[places.index(r)]) }.join +
    format('%04X', values[8])
end
