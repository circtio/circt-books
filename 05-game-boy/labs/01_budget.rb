# How much work is it to move a picture?
CYCLES = 17_556           # of the processor, for one picture
bytes = 160 * 144 * 2 / 8
puts "a picture:          #{bytes} bytes"
puts "moving all of them: #{bytes * 8} cycles with 8 for each byte"
puts "a picture lasts:    #{CYCLES} cycles"
puts

shapes = 20 * 18
puts "a map of shapes:    #{shapes} bytes, #{shapes * 8} cycles"
puts "one byte that says where the map begins: 8 cycles"
