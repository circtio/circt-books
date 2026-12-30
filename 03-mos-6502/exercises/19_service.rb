require_relative '../labs/17_word'
require_relative '../labs/19_cpu'

SERVICE = <<~'END'
  WHERE = $20
          .ORG $0200
          LDX #$FF
          TXS
          BRK
          .BYTE 1
          BRK
          .BYTE 2
          BRK
          .BYTE 1
  STOP:   JMP STOP
          .ORG $0300
  SERVE:  PHA
          TXA
          PHA
          TSX
          LDA $0104,X      ; the address that RTI will go to
          SEC
          SBC #1           ; the byte is just in front of it
          STA WHERE
          LDA $0105,X
          SBC #0
          STA WHERE+1
          LDX #0
          LDA (WHERE,X)
          TAX
          INC $40,X        ; box 41 counts service 1, box 42 service 2
          PLA
          TAX
          PLA
          RTI
          .ORG $FFFC
          .WORD $0200, SERVE
END
with_simulator(CPU6502) do |s|
  bench = Bench.new(s, fill(assemble(SERVICE)), irq_n: 1)
  finish_on(bench)
  puts "service 1: #{bench.memory[0x41]}, service 2: #{bench.memory[0x42]}"
  raise 'wrong' if bench.memory[0x41, 2] != [2, 1]
end
