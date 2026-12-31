require_relative '../labs/10_table'
require_relative '../labs/08_cpu'
require_relative '../labs/10_c'

bench = Bench.new(Cpu, program('../../exercises/10_chain'), start: 0x8000_0000).run(20_000_000)
puts bench.paper, "#{bench.ticks} ticks"
