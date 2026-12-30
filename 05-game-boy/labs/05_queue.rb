require_relative '04_land'
require_relative '04_picture'
require_relative '05_screen'

desk = Pocket.new(picture_machine(:Picture, Screen),
                  {video__bytes: land_memory}, {bgp: 0b11100100})
desk.pictures(2)
desk.save('05_queue')

# Watch the two machines at the beginning of a line.
desk.run(1) until desk.look(:tick) == 80
desk.run(1) until desk.look(:tick) == 80
puts 'tick  fetcher   left  dot'
30.times do
  stage = desk.look(:screen__stage)
  doing = ['number', 'number', 'low', 'low', 'high', 'high', 'waits'][stage]
  dot = desk.look(:shift) == 1 ? desk.look(:dot) : '-'
  puts format('%4d  %-8s  %3d   %s', desk.look(:tick), doing,
              desk.look(:screen__left), dot)
  desk.run(1)
end
ticks = 31
ticks += 1 while desk.run(1) && desk.look(:screen__drawing) == 1
puts "a line is ready after #{ticks} ticks"
