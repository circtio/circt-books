require_relative '07_table'
require_relative '13_core'
require_relative '12_watch'

bytes, = assemble(<<~END)
          li   a0, 5
          addi a1, a0, 1
          add  a2, a0, a1
          sw   a2, 0x100(zero)
          lw   a3, 0x100(zero)
          addi a4, a3, 1
          add  a5, a4, a3
END
bench = Bench.new(Core, bytes)
watch(bench, bytes, 12)
registers(bench, 'a0', 'a1', 'a2', 'a3', 'a4', 'a5')
