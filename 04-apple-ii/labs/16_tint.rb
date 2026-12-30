require_relative '03_desk'

# How much red, green and blue each of the four places brings,
# in percent. All four together make white.
PLACES = [[53, 9, 34], [20, 18, 75], [-3, 41, 16], [30, 32, -25]]

class Desk
  alias paint_gray paint

  # A color television looks at four dots at a time, wherever it is.
  def paint(row)
    return paint_gray(row) if @s.peek('color') == 0

    wide = [0, *row, 0, 0]
    row.each_index.flat_map { |x| tint(wide[x, 4], x) }
  end

  def tint(four, x)
    colors = four.each_with_index.map do |dot, i|
      PLACES[(x + i - 1) % 4].map { |share| share * dot }
    end
    colors.transpose.map { |shares| (shares.sum * 2.55).round.clamp(0, 255) }
  end
end
