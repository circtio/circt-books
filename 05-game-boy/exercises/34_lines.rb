require_relative '../labs/34_board'
require_relative '../labs/33_panel'
require_relative '../labs/17_console'

# One block of 16 bytes after each line: the processor counts meanwhile.
desk = console(<<~'END', pins: {keys: 0})
          .ORG $100
          LD A,$91
          LDH ($40),A
          LD C,$51
          LD A,$10
          LDH (C),A
          INC C
          XOR A
          LDH (C),A
          INC C
          LDH (C),A
          INC C
          LDH (C),A
          LD A,$87         ; 8 blocks, one for each line
          LDH ($55),A
  STAY:   JR STAY
          .ORG $1000
          .BYTE 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16
END
seen = Hash.new { |all, line| all[line] = [] }
desk.run(1) until desk.look(:boy__carrying) == 1
5000.times do
  if desk.look(:boy__carrying) == 1
    seen[desk.look(:boy__line)] << desk.look(:boy__tick)
  end
  desk.run(1)
end
seen.each { |line, ticks| puts "line #{line}: ticks #{ticks.first} to #{ticks.last}" }
