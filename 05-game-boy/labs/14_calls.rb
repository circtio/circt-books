require_relative '14_plans'
require_relative '12_bench'
require_relative '08_asm'

show_run(<<~'END', 8, registers: 'A F B')
          LD SP,$D000
          LD B,3
          CALL TWICE
  STOP:   JR STOP
  TWICE:  LD A,B
          ADD A,A
          RET NC
          LD A,255
          RET
END
puts "#{PLANS.compact.length} of 500 instructions have a plan"
