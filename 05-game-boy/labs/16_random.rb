require_relative '09_model'
require_relative '15_cpu'
require_relative '12_bench'

# HALT, STOP, DI and EI don't have a plan yet.
CODES = (0..255).select { |code| NAMES[code] } - [0x76, 0x10, 0xf3, 0xfb]

# One instruction in five is from the second page, and there any byte
# may follow.
def random_program(random)
  bytes = []
  while bytes.length < 65_536
    if random.rand(5) == 0
      bytes.push(0xcb, random.rand(256))
    else
      bytes << CODES[random.rand(CODES.length)]
    end
  end
  bytes.first(65_536)
end

# Fill the memory with instructions at random, and run the processor
# and the model side by side.
def side_by_side(s, seed, steps)
  random = Random.new(seed)
  memory = random_program(random)
  bench = Bench.new(s, memory.dup)
  model = Model.new(memory)
  seen = Hash.new(0)
  steps.times do
    before = model.log.length
    where = model.pc
    return seen unless CODES.include?(model.memory[where])

    old = model.registers
    model.step
    seen[model.last] += 1
    bench.step
    same = bench.at_fetch == old && bench.log.drop(before) == model.log.drop(before)
    raise "seed #{seed}: #{model.last} at #{where.to_s(16)}" unless same
  end
  seen
end

if $PROGRAM_NAME == __FILE__
  seen = Hash.new(0)
  with_simulator(SM83) do |s|
    400.times do |seed|
      side_by_side(s, seed, 200).each { |name, n| seen[name] += n }
    end
  end
  puts "#{seen.values.sum} instructions, #{seen.length} different ones, no difference"
end
