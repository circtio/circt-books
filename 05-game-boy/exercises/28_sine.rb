require_relative '../labs/27_listen'

# A smooth wave, and its picture in signs
sine = 32.times.map { |i| (7.5 + 7.5 * Math.sin(2 * Math::PI * i / 32)).round }
box = sine.each_slice(2).with_index.to_h { |(a, b), i| [0x30 + i, 16 * a + b] }
desk = play(box.merge({0x1a => 0x80, 0x1c => 0x20, 0x1d => 1750 % 256, 0x1e => 0x80 + 1750 / 256}))
puts "#{pitch(desk.listen(200))} per second, #{sine.join(' ')}"

# The short noise repeats after 127 steps, so it has a pitch.
[0x08, 0x18, 0x28, 0x38].each do |pace|
  desk = play({0x21 => 0xf0, 0x22 => pace, 0x23 => 0x80})
  seen = Array.new(6000) { desk.run(8) && desk.look(:boy__sound__four__level) }
  steps = (8..2000).find { |n| seen[0, 2500] == seen[n, 2500] }
  puts format('pace %02X: the same again after %d ticks, %.0f per second', pace, 8 * steps, 4_194_304.0 / (8 * steps))
end
