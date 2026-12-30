require_relative '03_squares'
require_relative '03_change'

# The squares again, with a scan that jumps to the left too early
change('02_scan.rb', 'Scan', 'EarlyScan',
       {'(column >= 48) & (column < 53)' => '(column >= 44) & (column < 49)'})
change('03_squares.rb', 'Squares', 'EarlySquares',
       {'instance :scan, Scan' => 'instance :scan, EarlyScan'})

desk = Desk.new(EarlySquares)
desk.pictures(2)
desk.save('03_early')
puts "the frame begins #{desk.rows[0].index(1)} half dots from the left"
