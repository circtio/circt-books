require_relative '18_cpu'
require_relative '10_show'

try_out(<<~'END', 8)
  .ORG $0300
START: LDX #$FF
  TXS
  LDA #42
  .ORG $FFFC
  .WORD START
END
