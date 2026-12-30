require_relative '02_scan'
require_relative '03_desk'
require_relative '04_font'

MESSAGE = 'HELLO FROM A SHIFT REGISTER'.ljust(40).bytes

# One line of letters, in the middle of the screen
class Sign < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  output :video
  output :sync
  instance :scan, Scan
  %i[tick column line last visible].each do |name|
    wire name, width: {tick: 4, column: 7, line: 9}.fetch(name, 1)
    port [:scan, name] => name
  end
  wire :place, width: 6
  wire :letter, width: 8
  wire :glyph_at, width: 9
  wire :glyph, width: 8
  wire :dots, width: 14
  wire :showing
  port :clk => [:scan, :clk]
  port :rst => [:scan, :rst]
  port [:scan, :sync] => :sync

  memory :message, depth: 64, width: 8, initial: MESSAGE
  async_read :letter, from: :message, addr: :place
  memory :font, depth: 512, width: 8, initial: FONT
  async_read :glyph, from: :font, addr: :glyph_at

  behavior do
    place <= column[5..0]
    glyph_at <= cat(letter[5..0], line[2..0])
    video <= showing & dots[0]
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    dots: 0, showing: 0
  } do
    # Each dot of the letter is two ticks wide.
    doubled = cat(*6.downto(0).flat_map { |i| [glyph[i], glyph[i]] })
    dots <= mux(last, doubled, dots >> 1)
    our_line = line[8..3] == 12
    showing <= mux(last, visible & our_line, showing)
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(Sign)
  desk.pictures(2)
  desk.save('04_sign')
  desk.rows[96, 8].each do |row|
    puts row.each_slice(2).map { |dot, _| dot == 1 ? '#' : '.' }.first(70).join
  end
end
