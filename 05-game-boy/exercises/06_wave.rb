require_relative '../labs/04_land'
require_relative '../labs/04_picture'
require_relative '../labs/06_screen'

# Another scx for every line
desk = Pocket.new(picture_machine(:Picture, Screen), {video__bytes: land_memory}, {bgp: 0xe4})
desk.pictures(1)
154.times do |line|
  desk.set(:scx, (8 * Math.sin(line / 8.0)).round % 256)
  desk.run(456)
end
desk.save('ex06_wave')
