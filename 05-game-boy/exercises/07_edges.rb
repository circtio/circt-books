require_relative '../labs/04_picture'
require_relative '../labs/07_letters'
require_relative '../labs/07_screen'

# How does the time for a line depend on the window?
desk = Pocket.new(picture_machine(:Picture, Screen),
                  {video__bytes: window_memory(['SCORE'])},
                  {bgp: 0xe4, control: 0xf1, wy: 0})
[7, 87, 166, 167].each do |wx|
  desk.set(:wx, wx)
  desk.pictures(1)
  desk.run(1) until desk.look(:tick) == 80 && desk.look(:line) == 50
  ticks = 1
  ticks += 1 while desk.run(1) && desk.look(:screen__drawing) == 1
  puts "wx = #{wx}: #{ticks} ticks"
end
desk.set(:control, 0xd1)
desk.pictures(1)
desk.run(1) until desk.look(:tick) == 80 && desk.look(:line) == 50
ticks = 1
ticks += 1 while desk.run(1) && desk.look(:screen__drawing) == 1
puts "no window: #{ticks} ticks"
