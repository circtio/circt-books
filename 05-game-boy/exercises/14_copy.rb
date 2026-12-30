require_relative '../labs/14_plans'
require_relative '../labs/12_bench'
require_relative '../labs/08_asm'

# Copy BC bytes from HL to DE, in two ways.
SLOW = <<~'END'
  COPY:   LD A,(HL+)
          LD (DE),A
          INC DE
          DEC BC
          LD A,B
          OR C
          JR NZ,COPY
          RET
END
# This one takes two numbers of one byte instead of BC: B inside, C outside.
FAST = <<~'END'
  COPY:   LD A,(HL+)
          LD (DE),A
          INC DE
          DEC B
          JR NZ,COPY
          DEC C
          JR NZ,COPY
          RET
END
with_simulator(SM83) do |s|
  {SLOW => 1024, FAST => 4}.each do |routine, count|
    text = " LD SP,$D000\n LD HL,$1000\n LD DE,$C000\n LD BC,#{count}\n CALL COPY\nSTAY: JR STAY\n#{routine}"
    memory = asm(text, names = {}, size: 65_536)
    1024.times { |i| memory[0x1000 + i] = i * 3 % 256 }
    bench = Bench.new(s, memory)
    bench.step until bench.pc == names['COPY']
    start = bench.log.length
    bench.step until bench.pc == names['STAY']
    right = bench.memory[0xc000, 1024] == bench.memory[0x1000, 1024]
    puts "#{right ? 'right' : 'wrong'}, #{bench.log.length - start} cycles, " \
         "#{((bench.log.length - start) / 1024.0).round(1)} for each byte"
  end
end
