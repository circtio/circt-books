dots = 1920 * 1080
in_a_second = dots * 3 * 60
puts "bytes in a picture:  #{dots * 3}"
puts "bytes in a second:   #{in_a_second}"
puts "dots in one tick:    #{(dots * 60 / 14_318_180.0).round(1)}"
