require_relative '10_cpu'
require_relative '10_show'

try_out(<<~'END', 13)
  .ORG $0200
  LDA #5
  TAX
  INX
  ASL A
  SEC
  SBC #3
END
