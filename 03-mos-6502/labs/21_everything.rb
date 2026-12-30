require_relative '10_random'
require_relative '20_cpu'

# Random programs again, but now with a finger on both request lines.
# The model is told when an interrupt is let in, and must then agree
# about everything that follows.
def poked_at(s, codes, seed, steps, used, taken)
  random = Random.new(seed)
  memory = Array.new(65_536) { codes[random.rand(codes.length)] }
  bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
  bench.cycle until bench.sync?
  bench.log.clear
  model = Model.new(memory.dup, bench.pc)
  steps.times do
    before = model.log.length
    if s.peek(:ask) == 1
      vector = s.peek(:nmi_waiting) == 1 ? 0xfffa : 0xfffe
      taken[vector] += 1
      model.interrupt(vector)
    else
      return model.log.length unless codes.include?(model.memory[model.pc])

      model.step
      used[model.last] += 1
    end
    loop do
      s.poke(:irq_n, random.rand(20) == 0 ? 0 : 1)
      s.poke(:nmi_n, random.rand(60) == 0 ? 0 : 1)
      bench.cycle
      break if bench.sync?
    end
    next if bench.log.drop(before) == model.log.drop(before) && bench.pc == model.pc

    raise "seed #{seed}: no agreement after #{MEANING[model.last]}"
  end
  model.log.length
end

if $PROGRAM_NAME == __FILE__
  used = Hash.new(0)
  taken = Hash.new(0)
  cycles = 0
  with_simulator(CPU6502) do |s|
    60.times { |seed| cycles += poked_at(s, MEANING.keys, seed, 400, used, taken) }
  end
  puts "#{cycles} cycles, #{used.values.sum} instructions, #{used.length} of 151 used"
  puts "#{taken[0xfffe]} IRQs and #{taken[0xfffa]} NMIs let in, no difference"
end
