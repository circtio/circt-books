require_relative '19_cpu'
require_relative '10_show'

COUNTING = <<~'END'
          .ORG $0200
  START:  CLI
  LOOP:   INX
          JMP LOOP
          .ORG $0300
  TAP:    INC $40
          RTI
          .ORG $FFFC
          .WORD START, TAP
END

if $PROGRAM_NAME == __FILE__
  memory = fill(assemble(COUNTING))
  with_simulator(CPU6502) do |s|
    bench = Bench.new(s, memory, irq_n: 1)
    12.times { bench.cycle }
    s.poke(:irq_n, 0)            # something has happened
    5.times { bench.cycle }
    s.poke(:irq_n, 1)
    show(bench, 25)
  end
  puts "box 0040 holds #{memory[0x40]}"
end
