require_relative '03_sum'

SCORE = <<~'END'
  SCORE = $20              ; six digits, the last two in $20
  POINTS = $23
          .ORG $0200
          SED              ; from here on, ADC counts in tens
          CLC
          LDX #0
          LDY #3
  NEXT:   LDA SCORE,X
          ADC POINTS,X
          STA SCORE,X
          INX              ; INX and DEY leave the carry alone
          DEY
          BNE NEXT
          CLD
  STOP:   JMP STOP
END

def digits(number)
  [number % 100, number / 100 % 100, number / 10_000].map { |part| part / 10 * 16 + part % 10 }
end

if $PROGRAM_NAME == __FILE__
  memory = fill(assemble(SCORE))
  memory[0x20, 3] = digits(7_950)
  [100, 50, 991_899, 1].each do |points|
    memory[0x23, 3] = digits(points)
    model = Model.new(memory, 0x0200)
    cycles = finish(model)
    shown = memory[0x20, 3].reverse.map { |byte| format('%02X', byte) }.join
    puts "+ #{points.to_s.rjust(6)}  #{shown}  #{cycles} cycles"
  end
  raise 'wrong score' if memory[0x20, 3] != [0, 0, 0]
end
