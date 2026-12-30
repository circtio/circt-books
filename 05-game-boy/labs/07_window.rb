require_relative '04_land'
require_relative '04_picture'
require_relative '07_screen'
require_relative '07_letters'

desk = Pocket.new(picture_machine(:Picture, Screen),
                  {video__bytes: window_memory([' APPLES 03 ', ' TIME  112 '])},
                  {bgp: 0b11100100, control: 0b11110001, scx: 100, wx: 79, wy: 8})
desk.pictures(2)
desk.save('07_window')
desk.set(:wx, 7)
desk.set(:wy, 128)
desk.set(:scx, 4)
desk.pictures(2)
desk.save('07_status')
