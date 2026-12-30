require_relative '23_cpu'
require_relative '17_word'

# A memory that needs some extra cycles for every read.
class SlowBench < Bench
  def initialize(s, memory, extra)
    super(s, memory, irq_n: 1, nmi_n: 1, enable: 1, ready: 1)
    @extra = extra
  end

  def cycle
    if @s.peek(:rw) == 1
      @s.poke(:ready, 0)
      @s.poke(:data_in, 0xff)
      @extra.times { @s.step(:clk).evaluate }
      @s.poke(:ready, 1).evaluate
    end
    super
  end
end

if $PROGRAM_NAME == __FILE__
  with_simulator(CPU6502) do |s|
    [0, 1, 5].each do |extra|
      memory = fill(assemble(PROGRAM))
      memory[0xfffd] = 2
      bench = SlowBench.new(s, memory, extra)
      useful = finish_on(bench)
      reads = bench.log.count { |what,| what == 'R' }
      puts "#{extra} extra: #{memory[0x40]} and #{memory[0x41]}, " \
           "#{useful + reads * extra} cycles"
      raise 'wrong' if memory[0x40, 2] != [24, 10]
    end
  end
end
