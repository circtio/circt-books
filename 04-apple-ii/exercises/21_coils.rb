require_relative '../labs/21_drive'
require_relative '../../03-mos-6502/labs/08_fast'

with_simulator(Drive) do |s|
  start = lambda do
    s.poke(:motor, 0).poke(:magnets, 0).poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
  end
  arm = lambda do |magnets, ticks|
    s.poke(:magnets, magnets)
    ticks.times { s.step(:clk) }
    s.evaluate.peek(:half_track)
  end
  [0b1100, 0b1000, 0b1001].each do |magnets|
    start.()
    puts format('from 10 with coils %04b: %d', magnets, arm.(magnets, 40_000))
  end
  # From half track 10 to 66: 56 steps
  [32_768, 32_000].each do |ticks|
    start.()
    place = 10
    56.times { |i| place = arm.(1 << (i + 3) % 4, ticks) }
    puts "#{ticks} ticks for each of 56 steps: #{place}"
  end
end
