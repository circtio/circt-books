require_relative '03_desk'
require_relative '04_font'
require_relative '05_where'

# Letters as the screen wants them, with bit 7 set
def page_of(lines)
  memory = Array.new(1024, 0xa0)
  lines.each_with_index do |line, row|
    codes = line.ljust(40).bytes.map { |code| code | 0x80 }
    memory[line_starts(0)[row], 40] = codes
  end
  memory
end

# Read the letters back from the picture
class Desk
  def letters
    names = {}
    64.times do |code|
      shape = FONT[code * 8, 8]
      name = (code < 32 ? code + 64 : code).chr
      names[shape.map { |row| row ^ 127 }] ||= name
      names[shape] = name
    end
    picture = rows
    24.times.map do |row|
      40.times.map do |column|
        shape = 8.times.map do |y|
          7.times.sum do |x|
            picture[row * 8 + y][column * 14 + x * 2] << x
          end
        end
        names.fetch(shape, '~')
      end.join.rstrip
    end
  end
end
