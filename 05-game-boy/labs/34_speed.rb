require_relative '34_board'
require_relative '33_panel'
require_relative '17_console'

# Count to 1000, then change the speed, and count to 1000 again.
RACE = <<~'END'
          .ORG $100
          LD SP,$DFFF
          CALL COUNT
          LD A,1
          LDH ($4D),A      ; change at the next STOP
          STOP
          NOP
          CALL COUNT
          LDH A,($4D)
          LD ($C001),A
  STAY:   JR STAY

  COUNT:  LD A,1
          LD ($C000),A
          LD BC,1000
  MORE:   DEC BC
          LD A,B
          OR C
          JR NZ,MORE
          XOR A
          LD ($C000),A
          RET
END
desk = console(RACE, pins: {keys: 0})
ticks = 0
times = []
until times.length == 5
  if desk.look(:boy__cpu_we) == 1 && (0xc000..0xc001).cover?(desk.look(:boy__cpu__addr_out))
    times << [ticks, desk.look(:boy__cpu__data_out)]
  end
  desk.run(1)
  ticks += 1
end
puts "slow: #{times[1][0] - times[0][0]} ticks"
puts "fast: #{times[3][0] - times[2][0]} ticks"
puts "FF4D: #{format('%02X', times[4][1])}"
