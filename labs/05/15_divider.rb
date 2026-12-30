require_relative '02_pins'

[1024, 16, 64, 256].each_with_index do |period, select|
  chip = wire_up(GB::Timer, reset: 1, ce: 1)
  edge(chip, :clk_sys)
  edge(chip, :clk_sys, reset: 0, cpu_sel: 1, cpu_wr: 1,
       cpu_addr: 3, cpu_di: 4 | select)
  drive(chip, cpu_wr: 0, cpu_addr: 1)
  last = 0
  changes = []
  (2..(period * 2)).each do |n|
    edge(chip, :clk_sys)
    value = chip.get_output(:cpu_do)
    changes << n if value != last
    last = value
  end
  raise changes.inspect unless changes == [period - 7, 2 * period - 7]
  puts "select #{select}, changes on #{changes.join(', ')}"
end
