require_relative '15_cpu'
require_relative '10_show'

try_out(<<~'END', 17, {0x20 => [0xfe, 0x02, 0, 0, 0x20, 0x03], 0x0300 => [0x55], 0x0320 => [0x66]})
  .ORG $0200
  LDY #2
  LDA ($20),Y
  LDX #4
  LDA ($20,X)
END
puts
try_out(<<~'END', 8, {0x12ff => [0x23, 0x42], 0x1200 => [0x81]})
  .ORG $0200
  JMP ($12FF)
  .ORG $8123
  NOP
END
