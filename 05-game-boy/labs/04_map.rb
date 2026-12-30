require_relative '04_land'
require_relative '04_picture'
require_relative '04_screen'

desk = Pocket.new(picture_machine(:Picture, Screen),
                  {video__bytes: land_memory}, {bgp: 0b11100100})
desk.pictures(2)
desk.save('04_map')
