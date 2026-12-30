require_relative '24_board'
require_relative '25_boot_rom'
require_relative '25_loader'
require_relative '26_game'
require_relative '26_play'

if $PROGRAM_NAME == __FILE__
  disk = starting_disk(game_bytes(speed: 40), place: 0x0c00)
  desk = Desk.new(AppleII, {rom__bytes: WHOLE_BYTES, disk__program: boot_card,
                            drive__surface: disk}, KEYS_UP)
  # Only the power is turned on. Wait until there's a ball.
  player = Player.new(desk)
  pictures = 0
  until player.ball && desk.letters[21].include?('SCORE')
    desk.pictures(1)
    pictures += 1
  end
  puts "the game begins after #{(pictures / 59.92).round(2)} seconds"
  60.times do
    desk.pictures(1)
    player.turn
  end
  desk.save('27_disk')
  puts desk.letters[21]
end
