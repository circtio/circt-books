require_relative '10_table'
require_relative '10_c'
require_relative '16_core'

{'matrix-slow' => 'rv32i', 'matrix' => 'rv32im'}.each do |name, march|
  bytes = program(name, march: march)
  bench = Bench.new(Core, bytes, start: 0x8000_0000).run
  printf "%-6s result %s, %6d instructions, %6d ticks\n", march, bench.paper.strip,
         bench.look(:count), bench.ticks
end
