require_relative '23_cpu'
require_relative '17_word'

BUG = <<~'END'
          .ORG $0200
  START:  LDA #42
          STA $0E          ; something we want to keep
          LDA #0
          LDX #3
  CLEAR:  STA $0B,X        ; clear three boxes, or so we think
          DEX
          BPL CLEAR
  STOP:   JMP STOP
          .ORG $FFFC
          .WORD START
END

# Go on until the processor is about to write in a certain box. The
# clock edge that would do it hasn't happened yet.
def stop_before_write(bench, s, box, limit: 1000)
  history = []
  limit.times do
    history << bench.pc if bench.sync?
    return history if s.peek(:rw) == 0 && s.peek(:addr) == box

    bench.cycle
  end
  nil
end

with_simulator(CPU6502) do |s|
  bench = Bench.new(s, fill(assemble(BUG)), irq_n: 1, nmi_n: 1, enable: 1, ready: 1)
  2.times do
    history = stop_before_write(bench, s, 0x0e)
    puts format('cycle %d: box 000E holds %02X, and %02X is about to go in',
                bench.log.length, bench.memory[0x0e], s.peek(:data_out))
    puts "  last instructions at #{history.last(3).map { |pc| format('%04X', pc) }.join(' ')}, " \
         "X=#{s.peek(:x_out)}"
    bench.cycle
  end
end
