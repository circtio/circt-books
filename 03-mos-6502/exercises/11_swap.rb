require_relative 'on_model'

model, cycles = on_model(<<~'END', 0x20 => [1, 2])
          .ORG $0200
          LDX $20
          LDY $21
          STX $21
          STY $20
  STOP:   JMP STOP
END
raise 'swap' if model.memory[0x20, 2] != [2, 1]
puts "swapped in #{cycles - 3} cycles"
