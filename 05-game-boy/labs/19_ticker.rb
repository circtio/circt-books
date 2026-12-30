require_relative '21_board'
require_relative '17_console'

# Count the pictures, and do nothing else.
TICKER = <<~'END'
          .ORG $40
          JP DONE
          .ORG $100
          XOR A
          LD ($C000),A
          LDH ($0F),A      ; forget what was asked before
          LD A,1
          LDH ($FF),A      ; only the end of the picture may ask
          LD A,$91
          LDH ($40),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP

  DONE:   PUSH AF
          LD A,($C000)
          INC A
          LD ($C000),A
          POP AF
          RETI
END

desk = console(TICKER, pins: {keys: 0})
desk.pictures(5)
seen = desk.writes([0xc000], 17_556 * 2)
puts "in the two pictures after that it writes #{seen.map(&:last).join(' and ')}"

# How long is it from the event to the first instruction?
desk.run(4) until desk.look(:boy__picture_done) == 1 || desk.look(:boy__line) == 144
start = desk.look(:boy__tick)
cycles = 0
cycles += 1 while desk.run(4) && !(desk.look(:boy__cpu__sync) == 1 && desk.look(:boy__cpu__addr_out) == 0x40)
puts "#{cycles} cycles from line 144 to address 0040"

# How much of the time does it sleep?
asleep = 17_556.times.count { desk.run(4); desk.look(:boy__cpu__stays) == 1 }
puts "asleep in #{asleep} of 17556 cycles"
