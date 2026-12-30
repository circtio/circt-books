require_relative '15_plans'
require_relative '12_bench'
require_relative '08_asm'

# Multiply B by C, with the answer in HL.
MULTIPLY = <<~'END'
          LD HL,0
          LD D,0
          LD E,C
          LD A,8
  NEXT:   SRL B            ; the lowest bit of B falls into C
          JR NC,SKIP
          ADD HL,DE
  SKIP:   SLA E            ; twice as much the next time
          RL D
          DEC A
          JR NZ,NEXT
  DONE:   NOP
END

with_simulator(SM83) do |s|
  [[13, 11], [255, 255], [0, 99], [100, 200]].each do |b, c|
    names = {}
    memory = asm("LD B,#{b}\nLD C,#{c}\n#{MULTIPLY}", names, size: 65_536)
    bench = Bench.new(s, memory)
    bench.step until bench.pc == names['DONE']
    cycles = bench.log.length
    bench.step
    answer = bench.at_fetch[6] * 256 + bench.at_fetch[7]
    puts "#{b} x #{c} = #{answer}, #{cycles - 4} cycles"
    raise 'wrong' unless answer == b * c
  end
end
puts "#{PLANS.compact.length} of 500 instructions have a plan"
