require_relative '02_scan'
require_relative '../../03-mos-6502/labs/08_fast'

with_simulator(Scan) do |s|
  s.poke(:rst, 1).step(:clk)
  s.poke(:rst, 0).evaluate

  # One picture, tick by tick
  ticks = shown = 0
  lengths = Hash.new(0)
  high = 0
  begin
    shown += s.peek(:visible)
    if s.peek(:sync) == 1
      high += 1
    elsif high > 0
      lengths[high] += 1
      high = 0
    end
    s.step(:clk).evaluate
    ticks += 1
  end until [s.peek(:tick), s.peek(:column), s.peek(:line)] == [0, 0, 0]

  puts "#{ticks} ticks in a picture, #{ticks / 262} in a line"
  puts "#{shown / 14} columns are visible"
  lengths.each { |length, n| puts "sync for #{length} ticks: #{n} times" }
  hz = 14_318_180.0
  puts "#{(hz / ticks).round(2)} pictures in a second"
  puts "#{(hz / ticks * 262).round} lines in a second"
  raise 'wrong count' unless ticks == 14 * 65 * 262 && shown == 14 * 40 * 192
end
