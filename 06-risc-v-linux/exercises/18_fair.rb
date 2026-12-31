require_relative '../labs/18_desk'
require_relative '../labs/18_board'
require_relative '../labs/10_c'
require_relative '../labs/09_change'

change('18_arbiter.rb', 'Arbiter', 'Other', {'mux(busy, who, d_ask)' => 'mux(busy, who, ~i_ask)'})
type = change('18_board.rb', 'Board', 'OtherBoard', {':arbiter, Arbiter,' => ':arbiter, Other,'})
desk = Desk.new(type, program('primes', march: 'rv32im'), start: 0x8000_0000)
[100, 1000, 100_000].each do |ticks|
  desk.s.runner_run_cycles(ticks)
  puts "#{ticks} ticks more, and #{desk.look(:count)} instructions are done"
end
