require_relative '../../05-game-boy/labs/15_plans'
require_relative '../../05-game-boy/labs/12_bench'
require_relative '../../05-game-boy/labs/08_asm'

# Add two numbers of 32 bits on the processor of the Game Boy.
SUM = <<~'END'
          LD HL,LEFT
          LD DE,RIGHT
          LD C,4
          XOR A
  NEXT:   LD A,(DE)
          ADC A,(HL)
          LD (HL+),A
          INC DE
          DEC C
          JR NZ,NEXT
  DONE:   NOP
          .ORG $100
  LEFT:   .BYTE $15,$CD,$5B,$07
  RIGHT:  .BYTE $B1,$68,$DE,$3A
END

with_simulator(SM83) do |s|
  names = {}
  bench = Bench.new(s, asm(SUM, names, size: 65_536))
  bench.step until bench.pc == names['DONE']
  puts "sum:    #{bench.memory[names['LEFT'], 4].reverse.map { |b| format('%02x', b) }.join}"
  puts "cycles: #{bench.log.length}, with #{bench.log.count { |row| row[0] != '-' }} visits to the memory"
end
