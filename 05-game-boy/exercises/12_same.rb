require_relative '../labs/12_plans'
require_relative '../labs/12_bench'
require_relative '../labs/08_asm'

# 1 in A if B and C are different, 0 if not, and no jump
with_simulator(SM83) do |s|
  [[7, 9], [9, 7], [5, 5], [0, 128]].each do |b, c|
    code = asm(<<~END, size: 65_536)
              LD B,#{b}
              LD C,#{c}
              LD A,B
              XOR C
              ADD A,$FF        ; a carry, unless A is 0
              LD A,0           ; LD leaves the flags alone
              ADC A,0
              NOP
    END
    bench = Bench.new(s, code)
    8.times { bench.step }
    puts "#{b}, #{c}: #{bench.at_fetch[0]}"
  end
end
