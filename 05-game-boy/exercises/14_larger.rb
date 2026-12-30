require_relative '../labs/14_plans'
require_relative '../labs/12_bench'
require_relative '../labs/08_asm'

# The larger one of B and C, in A
code = asm(<<~'END', names = {}, size: 65_536)
          LD A,B
          CP C
          JR NC,DONE
          LD A,C
  DONE:   NOP
END
with_simulator(SM83) do |s|
  [[7, 9], [9, 7], [200, 100]].each do |b, c|
    bench = Bench.new(s, [0x06, b, 0x0e, c] + code[0, names[:size]] + [0] * 60_000)
    bench.step until bench.pc == names['DONE'] + 4
    bench.step
    puts "#{b}, #{c}: #{bench.at_fetch[0]}"
  end
end
