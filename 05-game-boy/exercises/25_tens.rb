require_relative '../labs/29_board'
require_relative '../labs/17_console'

# A stopwatch that counts sixteenths of a second, in tens
WATCH = <<~'END'
          .ORG $50
          LD HL,$C000
          JP TICK
          .ORG $100
          LD SP,$DFFF
          XOR A
          LD ($C000),A
          LDH ($06),A
          LDH ($0F),A
          LD A,4           ; 4096 steps in a second, 256 steps for each round
          LDH ($07),A
          LDH ($FF),A
          EI
  SLEEP:  HALT
          NOP
          JR SLEEP
  TICK:   LD A,(HL)
          ADD A,1          ; not INC: DAA needs the carry
          DAA
          LD (HL),A
          RETI
END
desk = console(WATCH, pins: {keys: 0})
seen = []
cycles = 0
while seen.length < 11
  if desk.look(:boy__cpu__wr) == 1 && desk.look(:boy__cpu__addr_out) == 0xc000
    seen << [desk.look(:boy__cpu__data_out), cycles]
    # Nothing happens now for a long time.
    desk.run(4 * 65_000)
    cycles += 65_000
  end
  desk.run(4)
  cycles += 1
end
seen.each_cons(2) { |(_, a), (byte, b)| puts format('%02X  after %d cycles', byte, b - a) }
