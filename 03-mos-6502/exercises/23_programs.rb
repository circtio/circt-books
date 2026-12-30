require_relative 'change'
require_relative '../labs/23_cpu'

PINS = {irq_n: 1, nmi_n: 1, enable: 1, ready: 1}

# A bench that pulls ready down when it feels like it
class MoodyBench < Bench
  def cycle
    @random ||= Random.new(1)
    while @random.rand(3) == 0
      reading = @s.peek(:rw) == 1
      break unless reading

      @s.poke(:ready, 0).poke(:data_in, @random.rand(256))
      @s.step(:clk).evaluate
      @waits = (@waits || 0) + 1
    end
    @s.poke(:ready, 1).evaluate
    super
  end

  attr_reader :waits
end

def reach(bench, address, times)
  loop do
    times -= 1 if bench.sync? && bench.pc == address
    return if times == 0

    bench.cycle
  end
end

with_simulator(CPU6502) do |s|
  codes = MEANING.keys
  20.times do |seed|
    random = Random.new(seed)
    memory = Array.new(65_536) { codes[random.rand(codes.length)] }
    plain = Bench.new(s, memory.dup, PINS)
    1500.times { plain.cycle }
    moody = MoodyBench.new(s, memory.dup, PINS)
    1500.times { moody.cycle }
    raise "seed #{seed}" if plain.log != moody.log
  end
  puts '20 programs, the same with and without waiting'

  memory = fill(assemble(PROGRAM).merge(0xfffc => [0, 2]))
  bench = Bench.new(s, memory, PINS)
  double = memory.each_index.find { |box| memory[box, 2] == [0x0a, 0x60] }
  reach(bench, double, 3)
  puts format('at %04X for the third time, with A = %d', bench.pc, s.peek(:a_out))

  bench = Bench.new(s, memory, PINS)
  writers = []
  current = nil
  while bench.log.length < 75
    current = bench.pc if bench.sync?
    what, address, = bench.cycle
    writers << format('%04X', current) if what == 'W' && address.between?(0x100, 0x1ff)
  end
  puts "write to page one: #{writers.uniq.join(' ')}"
end
