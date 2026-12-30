require_relative 'pins'

v = Apple::VGAOutput.new('display')
drive(v, clk_14m: 0, video: 1, color_line: 1, hbl: 0, vbl: 0)
pulse(v)
rgb = [:vga_r, :vga_g, :vga_b]
raise 'white' unless outs(v, *rgb) == [15, 15, 15]
drive(v, hbl: 1)
raise 'black' unless outs(v, *rgb) == [0, 0, 0]
drive(v, hbl: 0, color_line: 0)
raise 'monochrome' unless outs(v, *rgb) == [15, 15, 15]

[[655,489], [656,490], [751,491], [752,492], [910,524]].each do |x, y|
  v.write_reg(:pixel_count, x)
  v.write_reg(:line_count, y)
  v.propagate
  pair = outs(v, :vga_hsync, :vga_vsync)
  p [x, y, *pair]
  raise 'sync' unless pair == [(656...752).cover?(x) ? 0 : 1,
                               (490...492).cover?(y) ? 0 : 1]
end
pulse(v)
raise 'wrap' unless [probe(v, :pixel_count), probe(v, :line_count)] == [0, 0]
