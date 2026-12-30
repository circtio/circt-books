require_relative '../labs/17_blocks'
require_relative '../labs/03_change'

change('16_scan.rb', 'Scan', 'EvenScan',
       {'mux(column == 44, tick == 15, tick == 13)' => '(tick == 13)'})
change('16_board.rb', 'AppleII', 'EvenApple',
       {'instance :scan, Scan' => 'instance :scan, EvenScan'})
rom = rom_of(SCREEN_ROM + KEYS_ROM + RESET_ROM + BLOCKS)
desk = Desk.new(EvenApple, {rom__bytes: rom}, KEYS_UP)
desk.pictures(6)
[80, 81, 82].each do |y|
  puts desk.paint(desk.rows[y])[3 * ((4 + 2 * 3) * 14 + 14), 3].join(' ')
end
