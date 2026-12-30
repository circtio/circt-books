require_relative 'pins'
t = Apple::TimingGenerator.new('divider')
drive(t, clk_14m: 0, text_mode: 1, page2: 0, hires: 0)
rises = []
lines = []
old_q = old_h = 0
1.upto(5820) do |tick|
  pulse(t)
  q, cas, ax, ras, pre, phi = outs(t, :q3, :cas_n, :ax, :ras_n, :pre_phi0, :phi0)
  h = probe(t, :h)
  rises << [tick, pre] if old_q == 0 && q == 1
  lines << tick if old_h == 127 && h == 0
  if tick <= 17
    puts format('%2d %d%d%d%d %d %d %3d', tick, q, cas, ax, ras, pre, phi, h)
  end
  if tick == 5815
    raise 'first cell' unless outs(t, :blank, :video_address) == [0, 0x0400]
  end
  old_q, old_h = q, h
end
raise 'Q3' unless rises.first(4) == [[3, 1], [10, 0], [17, 1], [24, 0]]
raise 'line starts' unless lines == [904, 1815, 2727, 3639, 4551, 5463]
puts "Line wraps at #{lines.join(', ')}"
