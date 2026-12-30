require_relative '12_board'
require_relative '13_monitor_rom'
require_relative '12_typing'
require_relative '05_letters'

if $PROGRAM_NAME == __FILE__
  desk = Desk.new(AppleII, {rom__bytes: rom_of(BIG_ROM)}, KEYS_UP)
  desk.pictures(3)
  desk.type("300:A9 C8 20 ED FD A9 C9 4C ED FD\r")
  desk.type("300.309\r")
  desk.type("300G\r")
  desk.type("FDED\r")
  desk.pictures(1)
  puts desk.letters.join("\n").rstrip
  desk.save('13_monitor')
end
