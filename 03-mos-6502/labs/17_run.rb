require_relative '17_cpu'
require_relative '10_show'

try_out(<<~'END', 16)
  .ORG $0200
  JSR SUB
  NOP
  .ORG $0300
SUB: LDA #7
  RTS
END
