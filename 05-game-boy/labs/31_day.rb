require_relative '29_board'
require_relative '17_console'
require_relative '30_game'

# Where does the processor spend its time? Note for every cycle of one
# picture which instruction it's working on, and find the name before it.
desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: game}, {keys: 0})
places = @game_names.select { |_, at| (0x40..0x3fff).cover?(at) }
parts = %w[START LOOP CLEAR COPY DARK BUTTONS DONE DIGITS CAVE DRAWCOL PLAN
           DICE ONTITLE NEWGAME ONWING CRASH TOUCH HIT COUNT ISROCK OVER
           SHOWBAT LOADBEST FLAP THUD LOUD BEAT NOTE KEYS]
places = places.slice(*parts).sort_by(&:last)
desk.pictures(12)
desk.set(:keys, 8)
desk.pictures(3)
desk.set(:keys, 0)
desk.run(4) until desk.look(:boy__scx) == 15 && desk.look(:boy__line) == 143

spent = Hash.new(0)
at_work = 0
17_556.times do
  desk.run(4)
  if desk.look(:boy__cpu__stays) == 1
    spent['asleep'] += 1
    next
  end
  at_work = desk.look(:boy__cpu__addr_out) if desk.look(:boy__cpu__sync) == 1
  name = at_work >= 0xff80 ? 'GO' : places.reverse.find { |_, at| at <= at_work }&.first
  spent[name || 'DONE'] += 1
end
spent.sort_by { |_, cycles| -cycles }.each do |name, cycles|
  puts format('%-8s %5d  %5.1f%%', name, cycles, cycles / 175.56)
end
