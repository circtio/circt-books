require_relative '../labs/04_sign'
require_relative '../labs/03_change'

def show(type, rows = 96..103, columns = 0..20)
  desk = Desk.new(type)
  desk.pictures(2)
  desk.rows[rows].each do |row|
    puts row.each_slice(2).map { |dot, _| dot == 1 ? '#' : '.' }[0, 7 * columns.size].join
  end
  puts
end

# A heart in place of the sign with the number 31
HEART = %w[..... .#.#. ##### ##### .###. ..#.. .....]
FONT[31 * 8, 7] = HEART.map do |row|
  row.chars.each_with_index.sum { |dot, i| dot == '#' ? 2 << i : 0 }
end
change('04_sign.rb', 'Sign', 'Heart',
       {'initial: MESSAGE' => "initial: 'I _ GATES'.ljust(40).bytes"})
show(Heart, 96..103, 0...9)

# The bits in the opposite order
change('04_sign.rb', 'Sign', 'Mirror',
       {'*6.downto(0).flat_map' => '*0.upto(6).flat_map'})
show(Mirror, 96..103, 0...9)

# Twice as large: each dot is four ticks wide and two rows high.
change('04_sign.rb', 'Sign', 'Big', {
  'wire :dots, width: 14' => 'wire :dots, width: 28',
  'place <= column[5..0]' => 'place <= cat(lit(0, width: 1), column[5..1])',
  'line[2..0])' => 'line[3..1])',
  '[glyph[i], glyph[i]]' => '[glyph[i]] * 4',
  'dots <= mux(last, doubled' => 'dots <= mux(last & ~column[0], doubled',
  'line[8..3] == 12' => 'line[8..4] == 6'
})
show(Big, 96..111, 0...10)
