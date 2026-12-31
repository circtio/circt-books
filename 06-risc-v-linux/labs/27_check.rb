require_relative '27_model'
require_relative '27_random'
require_relative '24_lockstep'
require_relative '21_desk'
require_relative '27_board'

[0, 1, 3].each do |mode|
  puts "In mode #{mode}:"
  lockstep(Board, 0...6) { |random| Modes.new(random, mode: mode, length: 1200).bytes }
end
