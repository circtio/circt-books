require_relative '02_scan'
require_relative '03_desk'
require_relative '05_ram'
require_relative '05_screen'
require_relative '05_letters'

# A screen and a memory, and nobody to change what's in it
class Page < CIRCT::Component
  input :clk
  input :rst
  output :video
  output :sync
  instance :scan, Scan
  instance :screen, Screen
  instance :ram, Ram
  port :clk => [[:scan, :clk], [:screen, :clk], [:ram, :clk]]
  port :rst => [[:scan, :rst], [:screen, :rst]]
  {tick: 4, column: 7, line: 9, last: 1, visible: 1}.each do |name, width|
    wire name, width: width
    port [:scan, name] => name
    port name => [:screen, name]
  end
  wire :addr, width: 16
  wire :data, width: 8
  wire :zero
  wire :zeros, width: 8
  port [:scan, :sync] => :sync
  port [:screen, :addr] => :addr
  port :addr => [:ram, :addr]
  port [:ram, :dout] => :data
  port :data => [:screen, :data_in]
  port [:screen, :video] => :video
  port :zero => [:ram, :we]
  port :zeros => [:ram, :din]
  behavior do
    zero <= 0
    zeros <= 0
  end
end

if $PROGRAM_NAME == __FILE__
  text = 24.times.map { |row| "THIS IS LINE #{row}" }
  text[5] = 'ALL OF THE LETTERS:'
  text[6] = (32..63).map(&:chr).join
  text[7] = (64..95).map(&:chr).join
  page = page_of(text)
  page[line_starts(0)[10], 40] = page[line_starts(0)[10], 40]
                                 .map { |code| code & 0x3f }
  desk = Desk.new(Page)
  desk.load(:ram__bytes, page, at: 0x0400)
  desk.pictures(2)
  desk.save('05_page')
  puts desk.letters
  raise 'something was misread' unless desk.letters == text
end
