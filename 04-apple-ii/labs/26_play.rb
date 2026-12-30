require_relative '24_board'
require_relative '26_game'
require_relative '16_tint'
require_relative '12_typing'
require_relative '05_letters'

# Plays the game as you would. It sees nothing but the picture and
# has nothing but the knob.
class Player
  attr_reader :path

  def initialize(desk)
    @desk = desk
    @path = []
  end

  # The ball is the white block between the wall and the bat.
  def ball
    rows = @desk.rows
    (10..37).each do |row|
      line = rows[row * 4 + 1]
      40.times do |column|
        return [column, row] if line[column * 14, 14].all?(1)
      end
    end
    nil
  end

  # Turn the knob so that the middle of the bat is under the ball.
  def turn
    column, row = ball
    return unless column

    @path << [column, row]
    place = (column - 2).clamp(0, 34)
    knob = (0..255).find { |value| value / 8 + value / 64 >= place }
    @desk.set(:knob0, knob + 1)
  end
end

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {rom__bytes: WHOLE_BYTES}, KEYS_UP)
  desk.load(:ram__bytes, game_bytes(speed: 40), at: 0x0c00)
  desk.pictures(3)
  desk.type("C00G\r")
  player = Player.new(desk)
  110.times do
    desk.pictures(1)
    player.turn
  end
  desk.save('26_play')
  puts "the ball was seen in #{player.path.length} pictures"
  puts "lowest row #{player.path.map(&:last).max}", desk.letters[21]
end
