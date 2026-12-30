require_relative '27_listen'

# An A: 131072 / (2048 - 1750) is 439.8 times in a second.
note = 1750
desk = play({0x11 => 0x80, 0x12 => 0xf0, 0x13 => note % 256, 0x14 => 0x80 + note / 256})
puts "#{pitch(desk.listen(200))} per second"

# A quarter of the time high, getting quieter, and stopped after a while
desk = play({0x11 => 0x40, 0x12 => 0xf2, 0x13 => note % 256, 0x14 => 0x80 + note / 256})
puts "quieter:  #{loudness(desk.listen(480), 16)}"
desk = play({0x11 => 0x80 + 32, 0x12 => 0xf0, 0x13 => note % 256, 0x14 => 0xc0 + note / 256})
puts "for 1/8 s: #{loudness(desk.listen(240), 16)}"
desk = play({0x10 => 0x16, 0x11 => 0x80, 0x12 => 0xf0, 0x13 => 0, 0x14 => 0x86})
puts "sweeping: #{8.times.map { pitch(desk.listen(30)) }.join(' ')}"
