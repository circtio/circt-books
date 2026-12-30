require_relative '29_board'
require_relative '17_console'
require_relative '30_game'

# A player who sees nothing but the picture. The bat is black, and the
# rock is dark. Where's the gap in the next pillar?
class Player
  attr_reader :bat

  def initialize(desk) = @desk = desk

  def look
    rows = @desk.rows.first(136)
    @bat = rows.index { |row| row[40, 16].include?(3) }
    columns = (0...160).step(4).map { |x| rows.map { |row| row[x] > 0 } }
    # A pillar has rock in row 12 or in row 120, and in more than 60 rows.
    ahead = columns.drop(8).find { |column| column.count(true) > 60 }
    @floor = ahead ? 135 - ahead.reverse.index(false) : 96
  end

  # Flap when the bat comes too close to the lower edge of the gap.
  def play
    look
    flap = @bat && @bat + 10 > @floor - 14 && !@down
    @desk.set(:keys, flap ? 1 : 0)
    @down = flap
    @desk.pictures(1)
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: game}, {keys: 0})
  desk.pictures(12)
  desk.save('30_title')
  desk.set(:keys, 8)
  desk.pictures(3)
  desk.set(:keys, 0)
  desk.pictures(2)
  desk.run(100) until desk.look(:boy__line) == 144 # a whole picture
  player = Player.new(desk)
  pictures = (ARGV[0] || 420).to_i
  pictures.times { player.play }
  puts "after #{pictures} pictures: SCX is #{desk.look(:boy__scx)}"
  desk.save('30_flying')

  # And now nobody touches the button any more.
  desk.set(:keys, 0)
  desk.pictures(75)
  desk.save('30_over')
end
