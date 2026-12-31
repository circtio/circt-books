require_relative '10_table'
require_relative '10_c'
require_relative '16_core'

# Look at every tick, and ask why no instruction leaves X.
%w[primes sort matrix].each do |name|
  bench = Bench.new(Core, program(name, march: 'rv32im'), start: 0x8000_0000)
  why = Hash.new(0)
  before = nil
  40_000.times do
    in_d = bench.inside(:d_pc)
    if bench.inside(:m_valid) == 1 && bench.inside(:m_maths) == 1
      why['multiplying'] += 1
    elsif bench.inside(:x_valid) == 1
      why['work'] += 1
    else
      # If D still has the same instruction, it was D that waited.
      why[in_d == before ? 'waiting for a load' : 'wrong path'] += 1
    end
    before = in_d
    bench.tick
  end
  puts name
  why.sort_by { |_, n| -n }.each { |reason, n| printf "  %5.1f%%  %s\n", n / 400.0, reason }
end
