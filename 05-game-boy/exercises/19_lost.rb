require_relative '../labs/21_board'
require_relative '../labs/17_console'

# A main program that counts in C002, and a handler that forgets to save
# what it uses. PUSH and POP can be left out.
def run(save, restore)
  desk = console(<<~END, pins: {keys: 0})
            .ORG $40
            #{save}
            LD A,99
            LD ($C000),A
            #{restore}
            RETI
            .ORG $100
            LD SP,$DFFF
            LD A,$91
            LDH ($40),A
            XOR A
            LDH ($0F),A
            INC A
            LDH ($FF),A
            EI
            XOR A
    NEXT:   INC A
            LD ($C002),A
            JR NEXT
  END
  seen = desk.writes([0xc002], 17_556 * 2).map(&:last)
  seen.each_cons(2).reject { |a, b| b == (a + 1) % 256 }
end
puts "without PUSH: #{run('', '').inspect}"
puts "with it:      #{run('PUSH AF', 'POP AF').inspect}"
