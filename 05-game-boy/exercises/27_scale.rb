require_relative '../labs/27_listen'

# A scale from A to A. Each of the twelve steps is a factor of 2 ** (1/12).
[0, 2, 4, 5, 7, 9, 11, 12].each do |step|
  wanted = 440 * 2**(step / 12.0)
  number = (2048 - 131_072 / wanted).round
  desk = play({0x11 => 0x80, 0x12 => 0xf0, 0x13 => number % 256, 0x14 => 0x80 + number / 256})
  puts format('%4d  %6.1f wanted, %6.1f heard', number, wanted, pitch(desk.listen(150)))
end
