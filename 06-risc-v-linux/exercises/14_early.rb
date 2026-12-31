require_relative '../labs/09_change'
require_relative '../labs/10_table'
require_relative '../labs/10_c'
require_relative '../labs/14_core'

# jal turns in D already. Then only one instruction is lost.
change('14_core.rb', 'Core', 'Early', {
  'wires waits: 1' => 'wires waits: 1, d_turn: 1',
  'x_taken <= x_jal | ' => '
    d_turn <= d_valid & is_jal & ~turn
    x_taken <= ',
  'mux(turn, x_target, mux(waits, pc, pc + 4))' =>
    'mux(turn, x_target, mux(d_turn, d_pc + is_imm, mux(waits, pc, pc + 4)))',
  'd_valid <= ~turn & mux' => 'd_valid <= ~turn & ~d_turn & mux'
})
{Core => 'in X', Early => 'jal in D'}.each do |type, how|
  %w[primes sort].each do |name|
    bench = Bench.new(type, program(name), start: 0x8000_0000).run
    puts format('%-9s %-7s %6d ticks, %.3f for each', how, name, bench.ticks, bench.ticks_each)
  end
end
