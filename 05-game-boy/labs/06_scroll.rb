require_relative '04_land'
require_relative '04_picture'
require_relative '06_screen'

desk = Pocket.new(picture_machine(:Picture, Screen),
                  {video__bytes: land_memory}, {bgp: 0b11100100})
desk.pictures(1)

def line_time(desk)
  desk.run(1) until desk.look(:tick) == 80
  ticks = 1
  ticks += 1 while desk.run(1) && desk.look(:screen__drawing) == 1
  ticks
end

[0, 3, 7, 8].each do |scx|
  desk.set(:scx, scx)
  desk.pictures(1)
  puts "scx #{scx}: #{line_time(desk)} ticks for a line"
end

# Is it the right piece of the map? Compare it with a picture that Ruby
# has put together.
world = LAND.flat_map do |row|
  8.times.map { |i| row.chars.map { |sign| LAND_TILES[sign][i] }.join }
end
world = world.map { |row| row.chars.map { |sign| SIGNS.index(sign) } }
random = Random.new(6)
12.times do
  scx, scy = random.rand(256), random.rand(256)
  desk.set(:scx, scx)
  desk.set(:scy, scy)
  desk.pictures(2)
  should = 144.times.map { |y| world[(y + scy) % 256].rotate(scx).first(160) }
  raise "#{scx}, #{scy}" unless desk.rows == should
end
puts 'twelve places on the map, all right to the dot'

desk.set(:scx, 100)
desk.set(:scy, 240)
desk.pictures(2)
desk.save('06_scroll')
