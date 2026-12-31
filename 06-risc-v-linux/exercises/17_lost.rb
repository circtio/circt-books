require_relative '../labs/09_change'
require_relative '../labs/10_table'
require_relative '../labs/10_c'
require_relative '../labs/16_core'

# The table never knows anything, so F always goes straight on.
change('15_fetch.rb', 'Fetch', 'Straight', {'known & entry[1]' => 'lit(0, width: 1)'})
change('16_core.rb', 'Core', 'StraightCore', {':fetch, Fetch,' => ':fetch, Straight,'})

{Core => 'with the table', StraightCore => 'without'}.each do |type, how|
  %w[primes sort matrix].each do |name|
    bench = Bench.new(type, program(name, march: 'rv32im'), start: 0x8000_0000)
    lost = 0
    before = nil
    40_000.times do
      in_d = bench.inside(:d_pc)
      empty = bench.inside(:x_valid) == 0
      lost += 1 if empty && in_d != before && !(bench.inside(:m_valid) == 1 && bench.inside(:m_maths) == 1)
      before = in_d
      bench.tick
    end
    puts format('%-15s %-7s %4.1f%% on the wrong path', how, name, lost / 400.0)
  end
end
