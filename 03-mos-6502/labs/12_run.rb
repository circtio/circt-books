require_relative '12_cpu'
require_relative '10_show'

try_out(<<~'END', 21, {0x02fe => [0x7f, 0x01, 0xaa], 0x20 => [1, 2, 3]})
  .ORG $0200
  LDX #1
  LDA $02FE,X     ; the next box, 02FF
  INX
  LDA $02FE,X     ; 0300, in the next page
  STA $02FE,X
  LDA $FF,X       ; page zero goes round
END
