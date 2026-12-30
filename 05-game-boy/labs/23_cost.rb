require_relative '07_letters'
require_relative '22_figures'
require_relative '22_picture'

desk = Pocket.new(Stage)
pins = {control: 0x93, bgp: 0xe4, obp0: 0xe4}
video = window_memory([])
video[0x700, 80] = figure_tiles

# How long does a line take with some objects on it?
line_time = lambda do |objects, scx = 0|
  desk.switch_on({video__bytes: video}.merge(object_memories(objects)), pins.merge(scx: scx))
  desk.run(1) until desk.look(:line) == 20 && desk.look(:tick) == 80
  ticks = 1
  ticks += 1 while desk.run(1) && desk.look(:screen__drawing) == 1
  ticks
end

apple = ->(x) { [x, 16, 0x74, 0] }
none = line_time.([])
puts "no objects: #{none} ticks"
puts "one apple at x = 0 to 7: +#{(0..7).map { |x| line_time.([apple.(x)]) - none }.join(', +')}"
puts "ten, side by side: +#{line_time.((0..9).map { |i| apple.(8 * i) }) - none}"
puts "ten, one on top of the other: +#{line_time.([apple.(40)] * 10) - none}"
