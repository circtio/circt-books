require_relative '20_cpu'
require_relative '10_show'

HANDLERS = <<~'END'
          .ORG $0200
  START:  CLI
  LOOP:   JMP LOOP
          .ORG $0300
  TAP:    INC $40
          RTI
          .ORG $0320
  ALARM:  INC $41
          RTI
          .ORG $FFFA
          .WORD ALARM, START, TAP
END

def count_calls(cycles, irq:, nmi:)
  memory = fill(assemble(HANDLERS))
  with_simulator(CPU6502) do |s|
    bench = Bench.new(s, memory, irq_n: 1, nmi_n: 1)
    order = []
    cycles.times do |i|
      s.poke(:irq_n, irq.include?(i) ? 0 : 1).poke(:nmi_n, nmi.include?(i) ? 0 : 1)
      what, address, = bench.cycle
      order << 'IRQ' if what == 'R' && address == 0xfffe
      order << 'NMI' if what == 'R' && address == 0xfffa
    end
    puts "IRQ #{memory[0x40]}, NMI #{memory[0x41]}  #{order.join(' ')}"
  end
end

if $PROGRAM_NAME == __FILE__
  nobody = 0...0
  count_calls(200, irq: 20...90, nmi: nobody)
  count_calls(200, irq: nobody, nmi: 20...90)
  count_calls(200, irq: nobody, nmi: 20...21)
  count_calls(200, irq: 20...60, nmi: 20...30)
end
