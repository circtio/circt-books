require_relative '13_plans'
require_relative '12_bench'
require_relative '08_asm'

show_run(<<~'END', 6, registers: 'A D E H L') { |bench| p bench.memory[0xc000, 2] }
          LD HL,DATA
          LD DE,$C000
          LD A,(HL+)
          LD (DE),A
          INC DE
          LD A,(HL+)
  DATA:   .BYTE 17,34
END
show_run(<<~'END', 5, registers: 'A F H L')
  LD HL,$12F0
  ADD HL,HL
  LD A,H
  LDH ($80),A
  NOP
END
puts "#{PLANS.compact.length} of 500 instructions have a plan"
