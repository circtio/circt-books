require_relative '07_letters'
require_relative '22_figures'
require_relative '22_picture'

def bat(x, y, frame, looks = 0)
  [[x, y, 0x70 + 2 * frame, looks], [x + 8, y, 0x70 + 2 * frame, looks + 0x20]]
end

if $PROGRAM_NAME == __FILE__
  video = window_memory([])
  video[0x700, 80] = figure_tiles
  objects = bat(40, 30, 0) + bat(80, 56, 1) + bat(116, 70, 0, 0x80) +
            bat(150, 20, 1) + bat(-6, 60, 0, 0x50)
  desk = Pocket.new(Stage, {video__bytes: video}.merge(object_memories(objects)),
                    {control: 0x97, bgp: 0xe4, obp0: 0xe0, obp1: 0x90})
  desk.pictures(2)
  desk.save('23_bats')

  # Twelve apples in one row
  apples = 12.times.map { |i| [4 + 13 * i, 40 + 2 * i % 6, 0x74, 0] }
  desk.switch_on({video__bytes: video}.merge(object_memories(apples)),
                 {control: 0x93, bgp: 0xe4, obp0: 0xe4})
  desk.pictures(2)
  desk.save('23_apples')
end
