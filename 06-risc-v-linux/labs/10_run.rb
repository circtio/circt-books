require_relative '10_table'
require_relative '08_cpu'
require_relative '10_c'

%w[hello primes sort].each do |name|
  bench = Bench.new(Cpu, program(name), start: 0x8000_0000)
  bench.run
  puts bench.paper
  puts "  #{program(name).length} bytes, about #{bench.ticks / 1000} thousand ticks"
end
