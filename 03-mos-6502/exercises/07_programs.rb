require_relative 'on_model'

LIVES = <<~'END'
          .ORG $0200
          SED
          LDA #$50
  NEXT:   SEC
          SBC #1
          INX              ; count the rounds, for a check
          CMP #0
          BNE NEXT
          CLD
  STOP:   JMP STOP
END
model, = on_model(LIVES)
raise 'lives' if model.x != 50
puts '50 down to 0'

CONVERT = <<~'END'
  NUMBER = $20
  TENS = $21               ; four digits, low half first
          .ORG $0200
          SED
          LDA #0
          STA TENS
          STA TENS+1
          LDX #8
  NEXT:   ASL NUMBER       ; the next bit goes into C
          LDA TENS
          ADC TENS         ; twice the total, and the bit
          STA TENS
          LDA TENS+1
          ADC TENS+1
          STA TENS+1
          DEX
          BNE NEXT
          CLD
  STOP:   JMP STOP
END
cycles = nil
256.times do |byte|
  model, cycles = on_model(CONVERT, 0x20 => [byte])
  shown = format('%02X%02X', model.memory[0x22], model.memory[0x21]).to_i
  raise byte.to_s if shown != byte
end
puts "256 bytes converted, #{cycles} cycles each"
