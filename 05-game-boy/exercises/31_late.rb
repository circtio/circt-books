require_relative '../labs/29_board'
require_relative '../labs/17_console'
require_relative '../labs/30_game'

# When does the game write into the picture memory, and when does it
# write for the last time? After line 153 it would be too late.
desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: game}, {keys: 0})
desk.pictures(12)
desk.set(:keys, 8)
desk.pictures(3)
desk.set(:keys, 0)
last = []
12.times do
  desk.run(100) until desk.look(:boy__line) == 143
  desk.run(4) until desk.look(:boy__line) == 144
  latest = 0
  while desk.look(:boy__line) >= 144
    if desk.look(:boy__cpu__wr) == 1 && (0x8000..0x9fff).cover?(desk.look(:boy__cpu__addr_out))
      latest = (desk.look(:boy__line) - 144) * 114 + desk.look(:boy__tick) / 4
    end
    desk.run(4)
  end
  last << latest
end
puts "last write, in cycles after the picture: #{last.join(' ')}"
puts "of 1140; the longest is #{(last.max / 11.4).round}%"
