require_relative '33_model'
require_relative '33_random'
require_relative '24_lockstep'
require_relative '21_desk'
require_relative '33_board'

mode = (ARGV[0] || 0).to_i
puts "In mode #{mode}:"
lockstep(Board, 0...8) { |random| Short.new(random, mode: mode).bytes }
