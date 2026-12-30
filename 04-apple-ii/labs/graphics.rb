require_relative 'glyph'

def pixels(code, hires, vc = 0, h0 = 0, blank = 0)
  v = video_unit
  drive(v, text_mode: 0, hires_mode: hires, ld194: 1, ldps_n: 1,
        dl: code, vc: vc, h0: h0, blank: blank)
  3.times { pulse(v) }
  raise 'mode' unless outs(v, :color_line, :hires) == [1, hires]
  drive(v, ld194: 0)
  pulse(v)
  drive(v, ld194: 1)
  8.times.map { pulse(v); v.get_output(:video) }.join
end

if __FILE__ == $PROGRAM_NAME
  rows = [pixels(0x0d, 1), pixels(0x8d, 1), pixels(0x42, 0),
          pixels(0x42, 0, 1), pixels(0x42, 0, 0, 1), pixels(0xff, 1, 0, 0, 1)]
  puts rows
  raise 'shift or rotate' unless rows ==
    %w[10110000 01011000 01000100 00100010 00010001 00000000]

  v = video_unit
  drive(v, text_mode: 0, hires_mode: 1, mixed_mode: 1, v2: 0, v4: 1)
  flags = 3.times.map { pulse(v); outs(v, :color_line, :hires) }
  drive(v, v2: 1)
  flags += 3.times.map { pulse(v); outs(v, :color_line, :hires) }
  p flags
  raise 'pipeline' unless flags == [[1,0], [1,0], [1,1], [0,1], [0,1], [0,0]]
end
