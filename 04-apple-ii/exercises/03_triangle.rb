require_relative '../labs/03_squares'
require_relative '../labs/03_change'

change('03_squares.rb', 'Squares', 'Triangle', {
  'light = visible & (frame | (column[1] ^ line[4]))' => <<~'END'.strip
    # 24 * column <= 5 * line, because 5 / 24 is 40 / 192
    left = cat(lit(0, width: 1), column, lit(0, width: 4)) +
           cat(lit(0, width: 2), column, lit(0, width: 3))
    right = cat(lit(0, width: 1), line, lit(0, width: 2)) +
            cat(lit(0, width: 3), line)
    light = visible & (left <= right)
  END
})
desk = Desk.new(Triangle)
desk.pictures(3)
desk.save('ex_triangle')
puts [0, 5, 100, 191].map { |y| desk.rows[y].sum / 14 }.join(' ')
