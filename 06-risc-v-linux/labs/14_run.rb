require_relative '07_table'
require_relative '14_core'
require_relative '12_watch'

bytes, = assemble(<<~END)
          li   a0, 2
  AGAIN:  addi a0, a0, -1
          bnez a0, AGAIN
          li   a1, 1
          li   a2, 2
          li   a3, 3
END
bench = Bench.new(Core, bytes)
watch(bench, bytes, 13)
registers(bench, 'a0', 'a1', 'a2', 'a3')
