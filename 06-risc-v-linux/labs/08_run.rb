require_relative '04_model'
require_relative '07_table'
require_relative '08_cpu'

# The largest number of a list
bytes, names = assemble(<<~END)
          la   a0, LIST
          li   a1, 7
          jal  ra, LARGEST
  DONE:   j    DONE

  # a0: where the list is, a1: how many.  The answer comes in a0.
  LARGEST: lw   t0, 0(a0)
  NEXT:   addi a0, a0, 4
          addi a1, a1, -1
          beq  a1, zero, OUT
          lw   t1, 0(a0)
          bge  t0, t1, NEXT
          addi t0, t1, 0
          j    NEXT
  OUT:    addi a0, t0, 0
          jalr zero, ra, 0

  LIST:   .word 12, -5, 3000, 70000, 69999, 1, -70000
END

bench = Bench.new(Cpu, bytes)
trail = []
trail << bench.step[0] until bench.look(:done_pc) == names['DONE']
puts "a0 = #{bench.x[10]} after #{bench.ticks} ticks"
puts trail.chunk_while { |a, b| b == a + 4 }.map { |run| format('%02x-%02x', run[0], run[-1]) }.join('  ')
