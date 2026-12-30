require_relative '02_scan'
require_relative '02_desk'

# A machine without a memory: four stripes, and a frame around them
class Stripes < CIRCT::Component
  input :clk
  input :rst
  output :dot, width: 2
  output :shift
  output :latch
  output :top
  wire :tick, width: 9
  wire :line, width: 8
  wire :last
  wire :on
  instance :scan, Scan
  port :clk => [:scan, :clk]
  port :rst => [:scan, :rst]
  port :on => [:scan, :on]
  port [:scan, :tick] => :tick
  port [:scan, :line] => :line
  port [:scan, :last] => :last

  behavior do
    on <= 1
    x = local(:x, (tick - 80)[7..0], width: 8)
    shift <= (tick >= 80) & (tick < 240) & (line < 144)
    latch <= (tick == 240) & (line < 144)
    top <= (line == 153)
    frame = (x == 0) | (x == 159) | (line == 0) | (line == 143)
    dot <= mux(frame, 3, case_select(x[7..5], {0 => 0, 1 => 1, 2 => 2, 3 => 3},
                                     default: 0))
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Pocket.new(Stripes)
  desk.pictures(2)
  desk.save('02_stripes')
  puts desk.rows[10].join
  puts "#{desk.rows.length} rows, #{desk.rows.map(&:length).uniq} dots"
end
