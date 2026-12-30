require_relative 'on_model'

INSIDE = <<~'END'
          .ORG $0200
          LDX #1
          LDA $20
          SEC
          SBC #$30         ; a digit is now 0 to 9, and all else is more
          CMP #10
          BCC YES
          DEX
  YES:    STX $40
  STOP:   JMP STOP
END
256.times do |byte|
  model, = on_model(INSIDE, 0x20 => [byte])
  raise byte.to_s if model.memory[0x40] != (byte.between?(0x30, 0x39) ? 1 : 0)
end
puts 'all 256 bytes'

LARGEST = <<~'END'
          .ORG $0200
          LDA $0320
          STA $40
          LDX #1
  NEXT:   LDA $40          ; is the best so far less than this one?
          SEC
          SBC $0320,X
          BVC SURE
          EOR #$80
  SURE:   BPL KEEP
          LDA $0320,X
          STA $40
  KEEP:   INX
          CPX #16
          BNE NEXT
  STOP:   JMP STOP
END
random = Random.new(2)
200.times do
  list = Array.new(16) { random.rand(256) }
  model, = on_model(LARGEST, 0x0320 => list)
  best = list.max_by { |byte| byte > 127 ? byte - 256 : byte }
  raise 'signed' if model.memory[0x40] != best
end
puts '200 signed lists'
