require_relative '../labs/29_board'
require_relative '../labs/17_console'
require_relative '../labs/30_game'

# A game that begins with 25 points, so that nobody has to earn them.
START = "XOR A\n        LDH (SCROLL),A\n        LDH (SCORE),A\n"
rom = game(START => "XOR A\n LDH (SCROLL),A\n LD A,$25\n LDH (SCORE),A\n XOR A\n")

# What's in the cartridge's RAM when the power comes on?
{'new battery' => [0x77, 0x13, 0x99, 0x99], 'best was 12' => [0x4b, 0x42, 0x12, 0],
 'best was 37' => [0x4b, 0x42, 0x37, 0]}.each do |name, saved|
  desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: rom,
                              cart__ram: saved + [0] * 8188}, {keys: 0})
  desk.pictures(12)
  desk.set(:keys, 8)
  desk.pictures(3)
  desk.set(:keys, 0)
  desk.pictures(25)
  written = desk.writes(0xa000..0xa003, 17_556 * 16).map { |_, byte| format('%02X', byte) }
  puts "#{name}: written #{written.empty? ? 'nothing' : written.join(' ')}"
end
