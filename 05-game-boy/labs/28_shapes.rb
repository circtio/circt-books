require_relative '27_listen'

# The wave channel plays 32 numbers of ours: here a stair up and down.
STAIR = (0..15).to_a + 15.downto(0).to_a
note = 1750
box = STAIR.each_slice(2).with_index.to_h { |(a, b), i| [0x30 + i, 16 * a + b] }
desk = play(box.merge({0x1a => 0x80, 0x1c => 0x20, 0x1d => note % 256, 0x1e => 0x80 + note / 256}))
wave = desk.listen(200)
puts "#{pitch(wave)} per second"
heights = wave.map { |left, _| left / 8 }
start = heights.each_cons(2).find_index([0, 1])
puts heights[start, 80].slice_when { |a, b| a != b }.map(&:first).join(' ')

# Noise: 8 ticks for each step. After how many steps does it repeat?
{0x00 => 70_000, 0x08 => 600}.each do |pace, steps|
  desk = play({0x21 => 0xf0, 0x22 => pace, 0x23 => 0x80})
  levels = Array.new(steps) do
    desk.run(8)
    desk.look(:boy__sound__four__level)
  end
  length = (1..steps - 200).find { |n| levels[0, 200] == levels[n, 200] }
  puts "pace #{format('%02X', pace)}: #{levels[0, 48].map { |l| l == 0 ? '.' : '#' }.join}"
  puts "         the same again after #{length} steps"
end
