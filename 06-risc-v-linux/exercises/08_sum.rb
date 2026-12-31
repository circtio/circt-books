require_relative '../labs/04_model'
require_relative '../labs/07_table'
require_relative '../labs/08_cpu'

bytes, names = assemble(<<~END)
          li   sp, 0x8000
          li   a0, 100
          call SUM
  DONE:   j    DONE

  SUM:    beqz a0, OUT           # nothing to add: the sum is 0
          addi sp, sp, -8
          sw   ra, 0(sp)
          sw   a0, 4(sp)
          addi a0, a0, -1
          call SUM
          lw   t0, 4(sp)
          add  a0, a0, t0
          lw   ra, 0(sp)
          addi sp, sp, 8
  OUT:    ret
END
bench = Bench.new(Cpu, bytes)
lowest = 0x8000
until bench.look(:done_pc) == names['DONE']
  bench.step
  lowest = [lowest, bench.x[2]].min if bench.x[2] > 0x1000
end
puts "sum #{bench.x[10]}, #{0x8000 - lowest} bytes of stack, #{bench.ticks} ticks"
