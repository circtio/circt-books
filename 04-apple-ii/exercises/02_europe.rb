require_relative '../labs/03_change'
require 'circt'
require_relative '../../03-mos-6502/labs/08_fast'

change('02_scan.rb', 'Scan', 'EuropeanScan', {
  'line == 261' => 'line == 311',
  '(line >= 224) & (line < 228)' => '(line >= 248) & (line < 252)'
})

with_simulator(EuropeanScan) do |s|
  s.poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate
  ticks = 0
  pulses = Hash.new(0)
  rises = []
  length = 0
  loop do
    if s.peek(:sync) == 1
      rises << [s.peek(:column), s.peek(:line)] if length == 0
      length += 1
    elsif length > 0
      pulses[length] += 1
      length = 0
    end
    s.step(:clk).evaluate
    ticks += 1
    break if %i[tick column line].all? { |name| s.peek(name) == 0 }
  end
  puts "#{ticks} ticks, #{(14_318_180.0 / ticks).round(2)} pictures a second"
  puts "pulses: #{pulses}"
  puts "the first five begin at #{rises.first(5).inspect}"
end
