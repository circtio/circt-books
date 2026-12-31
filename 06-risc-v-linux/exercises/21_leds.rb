require_relative '../labs/21_desk'
require_relative '../labs/21_board'
require_relative '../labs/10_c'
require_relative '../labs/09_change'

change('21_board.rb', 'Board', 'LampBoard', {
  "  output :count, width: 32\n" => "  output :count, width: 32\n  output :lamps, width: 8\n",
  'dev_in <= lit(0, width: 32)' => '
    dev_in <= mux(dev_at[31..12] == 0x10002, lamps.replicate(4), lit(0, width: 32))',
  'written: 0} do' => 'written: 0, lamps: 0} do
    stored = dev_want & dev_store & (dev_at[31..12] == 0x10002)
    lamps <= mux(stored, dev_out[7..0], lamps)'
})
computer = Computer.new(LampBoard, {0x8000_0000 => program('../../exercises/21_leds', march: 'rv32im')})
before = nil
until computer.look(:stopped) == 1
  computer.go(20)
  lamps = computer.look(:lamps)
  puts format('%6d  %s', computer.ticks, format('%08b', lamps).tr('01', '.O')) if lamps != before
  before = lamps
end
