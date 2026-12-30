require_relative 'change'
require_relative 'on_model'

RIGHT = 'mux(crossed, READ, FETCH)'
{'NeverAgain' => 'FETCH', 'AlwaysAgain' => 'READ'}.each do |name, wrong|
  type = change('12_cpu.rb', 'CPU6502', name, [[RIGHT, wrong]])
  with_simulator(type) do |s|
    # No branches yet, so the loads are written out.
    memory = fill(assemble(<<~'PROGRAM'))
            .ORG $0200
            LDX #2
            LDA #$80
            CLC
            ADC $02FE,X
            STA $40
            .ORG $0300
            .BYTE $AA
    PROGRAM
    bench = Bench.new(s, memory)
    5.times { bench.step }
    puts "#{name}: #{format('%02X', memory[0x40])} after #{bench.log.length} cycles"
  end
end

ONE = <<~'END'
          .ORG $0200
          LDA #0
          TAX
  NEXT:   STA $0400,X
          INX
          BNE NEXT
  STOP:   JMP STOP
END
TWO = <<~'END'
          .ORG $0200
          LDA #0
          TAX
  NEXT:   STA $0400,X
          STA $0480,X
          INX
          BPL NEXT
  STOP:   JMP STOP
END
[ONE, TWO].each do |program|
  model, cycles = on_model(program, 0x0400 => [9] * 256)
  raise 'not clear' if model.memory[0x0400, 256].sum != 0

  puts "cleared in #{cycles} cycles"
end
