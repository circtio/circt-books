require_relative '29_board'
require_relative '17_console'
require_relative '30_game'

# From the switch to the first picture: when is each part of the program
# reached for the first time?
desk = Pocket.new(Console, {boy__boot__bytes: quick_boot, cart__rom: game}, {keys: 0})
names = {0 => 'the boot ROM', 0x100 => 'the cartridge'}
{'START' => 'the game', 'CLEAR' => 'clearing the RAM', 'COPY' => 'copying',
 'CAVE' => 'digging the cave', 'LOUD' => 'sound on', 'LOOP' => 'the main loop',
 'DONE' => 'the first interrupt'}.each { |label, text| names[@game_names[label]] = text }
ticks = 0
picture_on = false
until names.empty?
  if desk.look(:boy__cpu__sync) == 1 && (text = names.delete(desk.look(:boy__cpu__addr_out)))
    puts format('%8.2f ms  %s', ticks / 4194.304, text)
  end
  if desk.look(:boy__control) > 127 && !picture_on
    picture_on = true
    puts format('%8.2f ms  picture on', ticks / 4194.304)
  end
  desk.run(4)
  ticks += 4
end
