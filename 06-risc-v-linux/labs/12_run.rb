require_relative '07_table'
require_relative '12_core'
require_relative '12_watch'

# Nobody needs a result before it's in the registers.
bytes, = assemble(<<~END)
          li   a0, 5
          li   a1, 7
          li   a2, 9
          li   a3, 11
          li   a4, 13
          add  a5, a0, a1
          add  a6, a1, a2
          sub  a7, a0, a3
          li   s2, 1
          sw   a5, 0x100(zero)
          lw   s3, 0x100(zero)
END
bench = Bench.new(Core, bytes)
watch(bench, bytes, 15)
registers(bench, 'a5', 'a6', 'a7', 's3')

# Here everybody does.
bytes, = assemble(<<~END)
          li   a0, 5
          addi a1, a0, 1
          addi a2, a0, 2
          addi a3, a0, 3
          addi a4, a0, 4
END
bench = Bench.new(Core, bytes)
10.times { bench.step if bench.ticks < 8 }
registers(bench, 'a0', 'a1', 'a2', 'a3', 'a4')
