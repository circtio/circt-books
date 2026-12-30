require_relative '02_scan'
require_relative '03_desk'

# A picture without a memory: every column is light or dark
# according to the counters.
class Squares < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  output :video
  output :sync
  wire :column, width: 7
  wire :line, width: 9
  wire :visible
  wire :last
  instance :scan, Scan
  port :clk => [:scan, :clk]
  port :rst => [:scan, :rst]
  port [:scan, :column] => :column
  port [:scan, :line] => :line
  port [:scan, :visible] => :visible
  port [:scan, :last] => :last
  port [:scan, :sync] => :sync

  sequential clock: :clk, reset: :rst, reset_values: {video: 0} do
    frame = (column == 0) | (column == 39) | (line == 0) | (line == 191)
    light = visible & (frame | (column[1] ^ line[4]))
    video <= mux(last, light, video)
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(Squares)
  desk.pictures(2)
  desk.save('03_squares')
  rows = desk.rows
  raise 'wrong corner' unless rows[0].first(28).all?(1)

  puts 'row 100, one dot of each column:'
  puts rows[100].each_slice(14).map { |dots| dots[7] }.join
end
