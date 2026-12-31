require_relative '28_model'
require_relative '29_random'
require_relative '24_lockstep'
require_relative '21_desk'
require_relative '29_board'

mode = (ARGV[0] || 0).to_i
puts "In mode #{mode}:"
lockstep(Board, 0...8) { |random| Pages.new(random, mode: mode).bytes }
