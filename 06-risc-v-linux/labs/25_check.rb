require_relative '24_model'
require_relative '25_random'
require_relative '24_lockstep'
require_relative '21_desk'
require_relative '25_board'

lockstep(Board, 0...12) { |random| Hurry.new(random, length: 1200).bytes }
