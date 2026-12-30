require_relative '21_board'
require_relative '17_console'
require_relative '21_read'

desk = console(<<~END, pins: {keys: 0})
          .ORG $100
  AGAIN:  CALL KEYS
          LD A,B
          LD ($C000),A
          JR AGAIN
  #{READ_KEYS}
END
names = %w[A B select start right left up down]
[0, 1, 0b1000, 0b10010, 0b11111111].each do |keys|
  desk.set(:keys, keys)
  desk.run(1000)
  seen = desk.writes([0xc000], 200).last[1]
  pressed = 8.times.select { |i| seen[i] == 1 }.map { |i| names[i] }
  puts format('%08b  %s', seen, pressed.join(', '))
  raise 'wrong' unless seen == keys
end
