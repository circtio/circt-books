require_relative '../../03-mos-6502/labs/03_sum'

SUM_100 = <<~'END'
          .ORG $0200
          LDX #0
          LDA #0
          CLC
  NEXT:   ADC $C000,X
          INX
          CPX #100
          BNE NEXT
  STOP:   JMP STOP
END

code = assemble(SUM_100)
memory = fill(code)
100.times { |i| memory[0xc000 + i] = i }
model = Model.new(memory, 0x0200)
model.step until model.pc == 0x020d
puts "6502: 13 bytes, #{model.log.length} cycles, sum #{model.a}"
