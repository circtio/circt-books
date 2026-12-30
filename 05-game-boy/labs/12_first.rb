require_relative '12_plans'
require_relative '12_bench'
require_relative '08_asm'

show_run(<<~'END', 8)
  LD H,$C0
  LD L,$00
  LD (HL),7
  LD A,5
  ADD A,(HL)
  LD B,A
  INC (HL)
  CP 12
END
puts "#{PLANS.compact.length} of 501 codes have a plan"
