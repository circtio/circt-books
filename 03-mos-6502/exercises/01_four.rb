require_relative 'on_model'

model, cycles = on_model(<<~'END', 0x0a => [0xf8, 0x19, 0x19, 0x10])
          .ORG $0200
          LDA $0A
          CLC
          ADC $0B
          CLC
          ADC $0C
          CLC
          ADC $0D
          STA $0E
  STOP:   JMP STOP
END
puts "#{model.memory[0x0e]}, #{cycles} cycles"
raise 'wrong' if model.memory[0x0e] != 58
