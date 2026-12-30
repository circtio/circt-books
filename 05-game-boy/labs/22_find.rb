require_relative '22_finder'
require_relative '../../03-mos-6502/labs/08_fast'

# Which objects does the finder keep, and does it tell them in the right
# order? Compare with a line of Ruby.
random = Random.new(22)
with_simulator(Finder) do |s|
  300.times do
    objects = Array.new(40) { [40 + random.rand(60), 8 * random.rand(21)] }
    line = 40 + random.rand(40)
    tall = random.rand(2)
    height = tall == 1 ? 16 : 8
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).poke(:line, line).poke(:tall, tall).poke(:done, 0)
    s.poke(:position, 255)
    80.times do |tick|
      y, x = objects[tick / 2]
      s.poke(:tick, tick).poke(:y, y).poke(:x, x).evaluate.step(:clk)
    end
    s.poke(:tick, 100)

    kept = objects.each_with_index.select { |(y, _), _| (0...height).cover?(line + 16 - y) }
    kept = kept.first(10).map { |(y, x), i| [x, i, line + 16 - y] }
    told = []
    (0..167).each do |position|
      s.poke(:position, position).poke(:done, 1).evaluate
      while s.peek(:hit) == 1
        told << [position, s.peek(:number), s.peek(:row)]
        s.step(:clk).evaluate
      end
    end
    raise "line #{line}" unless told == kept.sort
  end
end
puts '300 lines, always the right objects in the right order'
