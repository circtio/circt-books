require_relative '../labs/05_page'
require_relative '../labs/03_change'

def page_with(screen)
  change('05_page.rb', 'Page', "Page#{screen.name}",
         {'instance :screen, Screen' => "instance :screen, #{screen.name}"})
end

TEXT = 24.times.map { |row| "THIS IS LINE #{row}" }

# One line after the other. Two adders for 40 * row, and one for the column.
straight = change('05_screen.rb', 'Screen', 'Straight', {
  "    rows = cat(line[5..3], lit(0, width: 7))\n" =>
    "    rows = cat(line[7..3], lit(0, width: 5))\n",
  "    band = cat(lit(0, width: 3), line[7..6], line[7..6], lit(0, width: 3))\n" =>
    "    band = cat(lit(0, width: 2), line[7..3], lit(0, width: 3))\n"
})
desk = Desk.new(page_with(straight))
in_order = TEXT.map { |line| line.ljust(40) }.join.bytes.map { |b| b | 128 }
desk.load(:ram__bytes, in_order, at: 0x0400)
desk.pictures(2)
raise unless desk.letters == TEXT

puts 'a page in a straight order is shown correctly'
desk.load(:ram__bytes, page_of(TEXT), at: 0x0400)
desk.pictures(2)
puts 'and one in the order of the Apple II:', desk.letters.first(8)

late = change('05_screen.rb', 'Screen', 'Early', {'tick == 5' => 'tick == 0'})
desk = Desk.new(page_with(late))
desk.load(:ram__bytes, page_of(TEXT), at: 0x0400)
desk.pictures(2)
puts 'taken in tick 0:', desk.letters.first(2)
