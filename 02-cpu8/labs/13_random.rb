require_relative '13_fast'

def random_programs(ours, theirs, count, seed)
  rng = Random.new(seed)
  cycles = 0
  instructions = Hash.new(0)
  count.times do |n|
    memory = rng.bytes(65_536).bytes
    before = memory.dup
    wrong = difference(ours, theirs, memory, 100)
    return "program #{n}, #{wrong}" if wrong

    log = quick(ours, before, 100)
    cycles += log.length
    log.each { |row| instructions[row[3]] += 1 if row[0] == FETCH }
  end
  puts "#{count} programs, #{cycles} cycles, " \
       "#{instructions.length} of the 256 instructions were used"
  nil
end

if $PROGRAM_NAME == __FILE__
  with_simulator(CPU) do |ours|
    with_simulator(CPU8) do |theirs|
      wrong = random_programs(ours, theirs, 300, 42)
      raise wrong if wrong
    end
  end
end
