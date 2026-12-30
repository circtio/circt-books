# Take a small condition out of the screen, and see how many of the
# random scenes notice it.
require_relative '../../04-apple-ii/labs/03_change'
require_relative '../labs/22_finder'
MISTAKES = [
  ['the background goes on while an object waits', '& ~found & ~enters_window' => '& ~enters_window'],
  ['the queue isn\'t loaded while an object waits', '((left == 1) & moves))' => '(left == 1))'],
  ['objects cover the ones before them', '(queue & taken) | (fresh & ~taken)' => 'queue | fresh'],
  ['the row of the window counts every line', 'finished & in_window' => 'finished'],
  ['the object queue isn\'t emptied', 'mux(begins, lit(0, width: 8),
          mux(done, (queue & taken) | (fresh & ~taken), moved))' => 'mux(done, (queue & taken) | (fresh & ~taken), moved)'],
  ['an object may come in the tick of the window', '(drop == 0) & ~enters_window' => '(drop == 0)']
].freeze
name, changes = MISTAKES[(ARGV.shift || 0).to_i]
puts name
Screen = change('../../05-game-boy/labs/23_screen.rb', 'Screen', 'ScreenWithMistake', changes)
$LOADED_FEATURES << File.expand_path('../labs/23_screen.rb', __dir__)
load File.expand_path('../labs/23_random.rb', __dir__)
