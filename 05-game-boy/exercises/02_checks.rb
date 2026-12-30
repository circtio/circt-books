require_relative '../labs/02_stripes'
require_relative '../../04-apple-ii/labs/03_change'

# A board of squares, 16 dots wide
checks = change('../../05-game-boy/labs/02_stripes.rb', 'Stripes', 'Checks', {
  '(x == 0) | (x == 159) | (line == 0) | (line == 143)' => 'x[4] ^ line[4]',
  '1 => 1, 2 => 2, 3 => 3' => '1 => 0, 2 => 0, 3 => 0'
})
desk = Pocket.new(checks)
desk.pictures(2)
desk.save('ex02_checks')
puts desk.rows[0].first(40).join, desk.rows[16].first(40).join
