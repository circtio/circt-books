require_relative '../../labs/02/16_cpu'
require_relative '../../labs/02/13_random'

with_simulator(PatientCPU) do |ours|
  ours.poke(:mem_ready, 1)
  with_simulator(CPU) do |theirs|
    wrong = random_programs(ours, theirs, 100, 7)
    raise wrong if wrong
  end
end
puts 'ok'
