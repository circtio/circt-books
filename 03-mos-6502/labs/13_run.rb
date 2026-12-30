require_relative '13_cpu'
require_relative '10_show'

try_out(<<~'END', 16)
        .ORG $0200
        LDX #2
BACK:   DEX
        BNE BACK
        BEQ OVER
        .ORG $0217
OVER:   JMP $02F0
END
puts
try_out(<<~'END', 8)
        .ORG $0200
        JMP LATE
        .ORG $02FC
LATE:   BCC AFTER
        .ORG $0305
AFTER:  NOP
END
