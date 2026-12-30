require_relative '18_board'
require_relative '18_sound'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '18_tone_rom'

TUNE = <<~'END'
          .ORG $D000
  MAIN:   LDX #0
  NOTE:   LDA NOTES,X
          BEQ STOP
          STA PITCH
          LDA #40
          STA TIME+1
          STX $1B
          JSR TONE
          LDX $1B
          INX
          BNE NOTE
  STOP:   NOP
  MORE:   JMP STOP
  NOTES:  .BYTE 78, 78, 73, 65, 65, 73, 78, 87, 0
END

if $PROGRAM_NAME == __FILE__
  names = {}
  rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + TONE_ROM + TUNE, names)
  desk = Desk.new(AppleII, {rom__bytes: rom}, KEYS_UP)
  at = ->(name) { desk.look(:cpu__pc_out) == names[name] }
  desk.run(14) until at.('TONE')
  sound = []
  8.times do
    note = desk.listen(1000)
    note.concat(desk.listen(1)) until at.('NOTE')
    puts "#{(note.length / 1020.5).round} ms, #{pitch(note).round} per second"
    sound.concat(note)
    sound.concat(desk.listen(1)) until at.('TONE') || at.('MORE')
  end
  write_wav('tune.wav', sound)
end
