require_relative '16_cpu'
require_relative '10_show'

try_out(<<~'END', 24)
  .ORG $0200
  LDX #$FF
  TXS
  LDA #$81
  PHA
  PHP
  LDA #0
  PLP
  PLA
  NOP
END
