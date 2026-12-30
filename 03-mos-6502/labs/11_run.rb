require_relative '11_cpu'
require_relative '10_show'

memory = try_out(<<~'END', 20, {0x0a => [0xf8, 0x19], 0x0300 => [0x19]})
  .ORG $0200
  LDA $0A
  CLC
  ADC $0B
  CLC
  ADC $0300
  STA $0D
  NOP
END
puts "box 000D holds #{memory[0x0d]}"
raise 'wrong sum' if memory[0x0d] != 42
