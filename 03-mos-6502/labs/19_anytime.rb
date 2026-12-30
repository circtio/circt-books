require_relative '19_cpu'
require_relative '17_word'

# The adding program from Chapter 3, with interrupts let in, and a
# handler that uses all the registers but puts everything back.
PROGRAM_WITH_HANDLER = SUM.sub('LDX #0', "CLI\n          LDX #0") + <<~'END'
          .ORG $0320
  TAP:    PHA
          TXA
          PHA
          LDX #7
          LDA #$99
          SEC
          ADC #$77
          INC $50
          PLA
          TAX
          PLA
          RTI
          .ORG $FFFC
          .WORD $0200, TAP
END

with_simulator(CPU6502) do |s|
  tried = 0
  plain = Bench.new(s, fill(assemble(PROGRAM_WITH_HANDLER)), irq_n: 1)
  usual = finish_on(plain)
  (0...usual).each do |moment|
    bench = Bench.new(s, fill(assemble(PROGRAM_WITH_HANDLER)), irq_n: 1)
    moment.times { bench.cycle }
    s.poke(:irq_n, 0)
    bench.cycle until bench.memory[0x50] == 1
    s.poke(:irq_n, 1)
    finish_on(bench)
    raise "moment #{moment}" if bench.memory[0x40] != 42 || bench.memory[0x50] != 1
    tried += 1
  end
  puts "#{usual} cycles without an interrupt"
  puts "interrupted at #{tried} different moments, and the answer is always 42"
end
