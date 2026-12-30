require_relative '33_scene'
require_relative '30_game'

# Night at last: the game asks which machine it's on, and paints itself
# if there are colors.
NIGHT = [rgb(2, 3, 10), rgb(13, 9, 15), rgb(9, 6, 12), rgb(28, 28, 20)]
WORDS_COLORS = [rgb(5, 3, 8), 0, 0, rgb(31, 29, 14)]
BAT_AT_NIGHT = [0, rgb(31, 24, 20), rgb(20, 11, 24), rgb(29, 21, 31)]

COLORS_PART = <<~END
  COLORFUL: LDH A,($4F)    ; without a second memory here's nothing
          CP $FF
          RET Z
          LD A,1
          LDH ($4F),A
          LD HL,$9800      ; the map with palette 0,
          LD BC,1024
          XOR A
          CALL FILL
          LD HL,$9C00      ; and the window with palette 1
          LD BC,1024
          LD A,1
          CALL FILL
          XOR A
          LDH ($4F),A
          LD HL,NIGHT
          LD BC,$1068      ; 16 bytes to FF68 and FF69
          CALL PALETTE
          LD BC,$086A      ; and 8 to FF6A and FF6B
  PALETTE: LD A,$80
          LDH (C),A
          INC C
  PALETTE1: LD A,(HL+)
          LDH (C),A
          DEC B
          JR NZ,PALETTE1
          RET
  NIGHT:  .WORD #{(NIGHT + WORDS_COLORS).join(',')}
          .WORD #{BAT_AT_NIGHT.join(',')}
END

def night_game
  game("CALL CAVE\n" => "CALL CAVE\n CALL COLORFUL\n",
       "CLEAR:  XOR A" => "#{COLORS_PART}\nCLEAR:  XOR A")
end

if $PROGRAM_NAME == __FILE__
  desk = ColorPocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: night_game}, {keys: 0})
  desk.pictures(12)
  desk.set(:keys, 8)
  desk.pictures(3)
  desk.set(:keys, 0)
  # Without looking: a flap every 36 pictures keeps the bat where it is.
  desk.pictures(20)
  4.times do
    desk.set(:keys, 1)
    desk.pictures(2)
    desk.set(:keys, 0)
    desk.pictures(34)
  end
  desk.run(100) until desk.look(:boy__line) == 144
  desk.save('33_night')
end
