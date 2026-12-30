require_relative '../labs/24_read'
require_relative '../labs/03_change'

PAGE = page_of(['THIS CAME FROM TRACK 5, SECTOR 7.']).first(256)
CARDS = disk_of({[5, 7] => PAGE})

def failures(board, waiting)
  rom = rom_of(BIG_ROM + READ_ROM.sub('WAITING', waiting) + ONE_SECTOR)
  desk = Desk.new(board, {rom__bytes: rom, drive__surface: CARDS}, KEYS_UP)
  desk.pictures(56)
  desk.letters[23]
end

case ARGV[0]
when 'two' then puts "two NOPs: #{failures(AppleII, "NOP\n NOP")} failures"
when /^\d+$/
  ticks = ARGV[0].to_i
  change('21_drive.rb', 'Drive', 'OtherDrive', {'tick == 55' => "tick == #{ticks - 1}"})
  board = change('24_board.rb', 'AppleII', 'OtherApple',
                 {'instance :drive, Drive' => 'instance :drive, OtherDrive'})
  puts "#{ticks} ticks to a bit: #{failures(board, 'NOP')} failures"
else puts 'usage: 24_timing.rb two, or the number of ticks for a bit'
end
