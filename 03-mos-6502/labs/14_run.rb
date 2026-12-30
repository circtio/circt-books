require_relative '14_cpu'
require_relative '10_show'

memory = try_out(<<~'END', 14, {0x40 => [0xff, 0x01]})
  .ORG $0200
  INC $40
  BNE DONE
  INC $41
DONE: NOP
END
puts format('the number is now %02X%02X', memory[0x41], memory[0x40])
