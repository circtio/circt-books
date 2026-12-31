require_relative '../labs/04_model'
require_relative '../labs/07_table'
require_relative '../labs/08_cpu'

bytes, names = assemble(<<~END)
          la   a0, LIST
          li   a1, 6             # so many pairs in the first round
  ROUND:  mv   t0, a0
          mv   t1, a1
  PAIR:   lw   t2, 0(t0)
          lw   t3, 4(t0)
          ble  t2, t3, FINE
          sw   t3, 0(t0)
          sw   t2, 4(t0)
  FINE:   addi t0, t0, 4
          addi t1, t1, -1
          bnez t1, PAIR
          addi a1, a1, -1        # the largest is in its place
          bnez a1, ROUND
  DONE:   j    DONE
  LIST:   .word 12, -5, 3000, 70000, 69999, 1, -70000
END
bench = Bench.new(Cpu, bytes)
bench.step until bench.look(:done_pc) == names['DONE']
puts 7.times.map { |i| signed(bench.word(names['LIST'] + 4 * i)) }.join(' ')
puts "#{bench.ticks} ticks"
