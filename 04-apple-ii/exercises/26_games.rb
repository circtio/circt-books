require_relative '../labs/26_play'

def game_with(changes)
  text = GAME + BLOCKS_PART + RULES_PART
  changes.each do |old, new|
    raise "#{old} is there #{text.scan(old).length} times" if text.scan(old).length != 1

    text = text.sub(old) { new }
  end
  bytes = assemble(text, ROM_NAMES.dup).fetch(0x0c00)
  raise 'too long' if bytes.length > 0x0c00

  bytes
end

def play(desk, bytes, pictures)
  desk.switch_on({rom__bytes: WHOLE_BYTES}, KEYS_UP)
  desk.load(:ram__bytes, bytes, at: 0x0c00)
  desk.pictures(3)
  desk.type("C00G\r")
  player = Player.new(desk)
  pictures.times.map do
    desk.pictures(1)
    seen = player.ball
    player.turn
    seen
  end
end

# In how many pictures is there no ball between two that have one?
def gaps(seen)
  seen.each_cons(3).count { |before, now, after| before && !now && after }
end

FAST = {/SPEED:  .BYTE 90/ => 'SPEED:  .BYTE 40'}
desk = Desk.new(AppleII, {rom__bytes: WHOLE_BYTES}, KEYS_UP)
case ARGV[0]
when 'flicker'
  # Remember where the ball was, put down the new one, then take the old
  # one away. FLY must not take it for a brick, so it goes by its place.
  changes = FAST.merge(
    /^ *TURN:   JSR MOVEBAT\n *LDA .0  .*\n *JSR BALL\n *JSR FLY\n *LDA .15 .*\n *JSR BALL\n/ => <<~'END'
  TURN:   JSR MOVEBAT
          LDA X
          STA $5B
          LDA Y
          STA $5C
          JSR FLY
          LDA #15
          JSR BALL
          LDA $5C          ; did it move at all?
          CMP Y
          BNE WIPEOLD
          LDA $5B
          CMP X
          BEQ STAYS
  WIPEOLD: LDA #0
          STA COLOR
          LDA $5B
          STA COL
          LDA $5C
          STA ROW
          JSR SET
  STAYS:
    END
  )
  puts "drawn first: #{gaps(play(desk, game_with(changes), 160))} pictures out of 160 without a ball"
  puts desk.letters[21]
when 'wall'
  # Count the bricks. When there are none left, build again and go faster.
  # For the test there are only 2 bricks to a wall.
  changes = FAST.merge(
    /^ *STA SCORE\n(?= *LDA .3\n)/ => "          STA SCORE\n",
    /^ *BNE BUILD\n/ => "          BNE BUILD\n          LDA #BRICKS\n          STA $5D\n",
    /^ *LDA .4           ; and build/ => "  AGAIN1: LDA #4           ; and build",
    /^ *LDA SPEED\n/ => <<~'END'
          LDA $5D
          BNE SOME
          LDA SPEED        ; a tenth less, or so
          SEC
          SBC #5
          STA SPEED
          JMP AGAIN1
  SOME:   LDA SPEED
    END
  )
  bytes = begin
    old = ROM_NAMES.dup
    ROM_NAMES['BRICKS'] = 2
    changes[/^ *STA SCORE\n *CLD\n/] = "          STA SCORE\n          CLD\n          DEC $5D\n"
    game_with(changes)
  ensure
    ROM_NAMES.replace(old)
  end
  play(desk, bytes, 130)
  desk.save('ex_wall')
  puts desk.letters[21]
  row = desk.paint(desk.rows[9 * 4 + 1]).each_slice(14 * 3).count { |block| block.sum == 0 }
  puts "holes in the lowest row: #{row}"
when 'plain'
  puts "as it was: #{gaps(play(desk, game_with(FAST), 160))} pictures out of 160 without a ball"
else puts 'usage: 26_games.rb plain, flicker or wall'
end
