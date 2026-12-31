require_relative '24_model'
require_relative '24_random'
require_relative '24_lockstep'
require_relative '21_desk'
require_relative '24_board'

lockstep(Board, 0...12) { |random| Trouble.new(random, length: 1200).bytes }
