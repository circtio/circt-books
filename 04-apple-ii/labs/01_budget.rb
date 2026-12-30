CLOCK = 14_318_180
PICTURES = 60

letters = 40 * 24
dots = letters * 7 * 8
bytes = letters * 8 * PICTURES

puts "letters on the screen      #{letters}"
puts "dots on the screen         #{dots}"
puts "dots in a second           #{dots * PICTURES}"
puts "bytes to fetch in a second #{bytes}"
puts
puts "one tick of the clock      #{(1e9 / CLOCK).round(1)} ns"
puts "one cycle of the processor #{(14 * 1e9 / CLOCK).round} ns"
puts "cycles in one picture      #{CLOCK / 14 / PICTURES}"
