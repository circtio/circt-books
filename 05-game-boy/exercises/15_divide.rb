require_relative '../labs/15_plans'
require_relative '../labs/12_bench'
require_relative '../labs/08_asm'

# Divide HL by C: the answer in HL, what's left in A.
code = <<~'END'
          XOR A
          LD B,16
  NEXT:   ADD HL,HL        ; the highest bit of HL goes into A
          RLA
          CP C
          JR C,SMALL
          SUB C
          INC L            ; and a 1 into the answer
  SMALL:  DEC B
          JR NZ,NEXT
  DONE:   NOP
END
with_simulator(SM83) do |s|
  [[1000, 7], [65_535, 100], [42, 43]].each do |hl, c|
    memory = asm("LD HL,#{hl}\nLD C,#{c}\n#{code}", names = {}, size: 65_536)
    bench = Bench.new(s, memory)
    bench.step until bench.pc == names['DONE']
    cycles = bench.log.length - 5
    bench.step
    answer = bench.at_fetch[6] * 256 + bench.at_fetch[7]
    puts "#{hl} / #{c} = #{answer}, #{bench.at_fetch[0]} left, #{cycles} cycles"
    raise 'wrong' unless [answer, bench.at_fetch[0]] == hl.divmod(c)
  end
end
