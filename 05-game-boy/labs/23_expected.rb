# What the picture should be, worked out in Ruby from the memories and
# the registers, dot by dot. It's slow, and it doesn't know about queues.
class Expected
  def initialize(video, oam, r)
    @video = video
    @objects = oam.each_slice(4).to_a
    @r = r
  end

  def tile_color(box, row, column)
    low, high = @video[box + 2 * row, 2]
    2 * high[7 - column] + low[7 - column]
  end

  def background(x, y, map)
    number = @video[0x1800 + 0x400 * map + 32 * (y / 8) + x / 8]
    first = @r[:control][4] == 1 || number > 127 ? 0 : 0x1000
    tile_color(first + 16 * number, y % 8, x % 8)
  end

  def shade(palette, color) = palette >> 2 * color & 3

  def rows
    window_row = -1
    (0...144).map do |line|
      window = @r[:control][5] == 1 && line >= @r[:wy] && @r[:wx] < 167
      window_row += 1 if window
      tall = @r[:control][2] == 1 ? 16 : 8
      on_line = @objects.select { |y, *| (0...tall).cover?(line + 16 - y) }.first(10)
      # The one further left goes first, and then the earlier one.
      on_line = on_line.each_with_index.sort_by { |(_, x, *), i| [x, i] }.map(&:first)
      (0...160).map do |x|
        color = if window && x + 7 >= @r[:wx]
                  background(x + 7 - @r[:wx], window_row, @r[:control][6])
                else
                  background((x + @r[:scx]) % 256, (line + @r[:scy]) % 256, @r[:control][3])
                end
        color_with_objects(x, line, color, on_line, tall)
      end
    end
  end

  def color_with_objects(x, line, color, on_line, tall)
    on_line = [] if @r[:control][1] == 0
    on_line.each do |oy, ox, tile, looks|
      column = x + 8 - ox
      next unless (0..7).cover?(column)

      row = line + 16 - oy
      row = tall - 1 - row if looks[6] == 1
      column = 7 - column if looks[5] == 1
      tile &= 0xfe if tall == 16
      c = tile_color(16 * tile, row, column)
      next if c == 0
      break if looks[7] == 1 && color != 0

      return shade(looks[4] == 1 ? @r[:obp1] : @r[:obp0], c)
    end
    shade(@r[:bgp], color)
  end
end
