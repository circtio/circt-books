require_relative '../labs/03_squares'
require_relative '../labs/03_change'

# Sync begins in another column. Later than 64 means in the next line.
def squares_with(name, first, long: true)
  columns = (first...first + 5).map { |c| "(column == #{c % 65})" }.join(' | ')
  scan = change('02_scan.rb', 'Scan', "Scan#{name}", {
    '(column >= 48) & (column < 53)' => columns,
    'sync <= to_left | to_top' => long ? 'sync <= to_left | to_top' : 'sync <= to_left'
  })
  change('03_squares.rb', 'Squares', "Squares#{name}",
         {'instance :scan, Scan' => "instance :scan, #{scan.name}"})
end

[44, 48, 52, 73, 74].each do |first|
  desk = Desk.new(squares_with("At#{first}", first))
  desk.pictures(3)
  row = desk.rows[17]
  puts "sync at #{first}: light from #{row.index(1).inspect} to #{row.rindex(1).inspect}"
end
desk = Desk.new(squares_with('NoLong', 48, long: false))
desk.pictures(3)
bottom = desk.rows.index { |line| line.all?(1) }
puts "without the long pulse, the bottom of the frame is in row #{bottom}"
