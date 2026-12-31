require_relative '../labs/18_measure'
require_relative '../labs/20_board'

# How often does a store finish, and how often does the cache begin to
# write a line back?
bytes = program('sort', march: 'rv32im')
desk = Desk.new(Board, bytes, start: 0x8000_0000)
stores = lines = 0
before = 0
until desk.look(:stopped) == 1
  stores += 1 if desk.look(:done) == 1 && bytes[desk.look(:done_pc) - 0x8000_0000] & 127 == 0x23
  state = desk.look(:d_cache__state)
  lines += 1 if state == Cache::OUT && before != state
  before = state
  desk.tick
end
puts "#{stores} stores, #{lines} lines written back"
