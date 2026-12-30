require_relative '29_board'
require_relative '17_console'

# How often does the timer interrupt? It counts from 256 - n to 256.
def rate(how, n)
  desk = console(<<~END, pins: {keys: 0})
            .ORG $50
            LD HL,$C000
            INC (HL)
            RETI
            .ORG $100
            LD A,#{256 - n}
            LDH ($06),A
            LDH ($05),A
            LD A,#{4 + how}
            LDH ($07),A
            XOR A
            LDH ($0F),A
            LD A,4
            LDH ($FF),A
            EI
    SLEEP:  HALT
            NOP
            JR SLEEP
  END
  times = []
  cycle = 0
  while times.length < 4
    times << cycle if desk.look(:boy__cpu__wr) == 1 && desk.look(:boy__cpu__addr_out) == 0xc000
    desk.run(4)
    cycle += 1
  end
  times.each_cons(2).map { |a, b| b - a }.uniq
end

[[1, 100], [2, 100], [3, 100], [0, 10]].each do |how, n|
  cycles = rate(how, n)
  puts "how = #{how}, #{n} steps: every #{cycles.join(' or ')} cycles, " \
       "#{(1_048_576.0 / cycles[0]).round(1)} times a second"
end

# The counter listens to one bit of the long counter. Setting DIV to 0
# lets that bit fall too.
['LDH ($04),A', 'LDH ($10),A'].each do |order|
  desk = console(<<~END, pins: {keys: 0})
            .ORG $100
            XOR A
            LDH ($04),A
            LDH ($05),A
            LD A,4
            LDH ($07),A      ; a step every 256 cycles
            LD B,100
    WAIT:   DEC B            ; about 400 cycles
            JR NZ,WAIT
            XOR A
            #{order}
            NOP
            NOP
            LDH A,($05)
            LD ($C000),A
    STOP:   JR STOP
  END
  puts "#{order}: #{desk.writes([0xc000], 1000)[0][1]} steps"
end
