require_relative '../labs/03_squares'
require_relative '../labs/03_change'

change('03_squares.rb', 'Squares', 'Ramp', {
  "  wire :last\n" => "  wire :last\n  wire :tick, width: 4\n",
  "  port [:scan, :last] => :last\n" =>
    "  port [:scan, :last] => :last\n  port [:scan, :tick] => :tick\n",
  '    light = visible & (frame | (column[1] ^ line[4]))
    video <= mux(last, light, video)' => <<~'END'
    # Every spot has a number from 0 to 7. It's light if its bar has more.
    dot = tick[1]
    spot = cat(dot ^ line[0], line[0], tick[2] ^ line[1])
    inside = visible & (column >= 4) & (column < 36)
    bar = column[4..2] - 1
    video <= inside & (bar > spot)
  END
})
desk = Desk.new(Ramp)
desk.pictures(3)
desk.save('ex_ramp')
rows = desk.rows[8, 16]
# The dots are on the wire one column earlier than those of Squares.
puts 8.times.map { |i| rows.sum { |row| row[(3 + 4 * i) * 14 + 28, 28].sum } }.join(' ')
