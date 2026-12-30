require_relative '../labs/22_second'

random = Random.new(7)
with_simulator(CPU6502) do |mine|
  with_simulator(Second) do |theirs|
    MEANING.select { |_, (_, way)| way == :rel }.each do |code, (name, _)|
      different = 200.times.count do
        memory = one_instruction(code, random)
        a, finish = ours(mine, memory.dup, 34)
        b = run_second(theirs, memory.dup, 34)
        (FIRST...finish).any? { |i| a[i][0, 3] != b[i][0, 3] }
      end
      puts "#{name}: #{different} of 200"
    end
  end
end
