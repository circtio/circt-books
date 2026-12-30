require_relative '../labs/17_word'
require_relative '../labs/20_cpu'

BOTH = <<~'END'
          .ORG $0200
          CLI
  LOOP:   JMP LOOP
          .ORG $0300
  TAP:    PHA
          CLC
          LDA $40
          ADC #1
          STA $40
          LDA $41
          ADC #0
          STA $41
          PLA
          RTI
          .ORG $0340
  ALARM:  PHA
          CLC
          LDA $40
          ADC #1
          STA $40
          LDA $41
          ADC #0
          STA $41
          PLA
          RTI
          .ORG $FFFA
          .WORD ALARM, $0200, TAP
END
with_simulator(CPU6502) do |s|
  results = (0..50).map do |delay|
    bench = Bench.new(s, fill(assemble(BOTH)), irq_n: 1, nmi_n: 1)
    20.times { bench.cycle }
    s.poke(:irq_n, 0)
    bench.cycle until bench.memory && bench.log.last[1] == 0xfffe
    s.poke(:irq_n, 1)
    delay.times { bench.cycle }
    s.poke(:nmi_n, 0)
    300.times { bench.cycle }
    bench.memory[0x40] + 256 * bench.memory[0x41]
  end
  puts "should be 2: #{results.tally}"
end
