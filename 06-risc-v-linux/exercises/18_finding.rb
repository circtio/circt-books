require_relative '../labs/18_measure'
require_relative '../labs/18_board'
require_relative '../labs/09_change'

[1, 6, 20].each do |ticks|
  change('18_dram.rb', 'Dram', "Dram#{ticks}", {'FINDING = 6 ' => "FINDING = #{ticks} ",
                                                "wire :count, width: 5" => 'wire :count, width: 6',
                                                'count == cat(lit(0, width: 1), last)' => 'count == cat(lit(0, width: 2), last)',
                                                'lit(0, width: 5))' => 'lit(0, width: 6))'})
  type = change('18_board.rb', 'Board', "Board#{ticks}", {':dram, Dram,' => ":dram, Dram#{ticks},"})
  puts "#{ticks + 1} ticks for a word"
  measure(type)
end
