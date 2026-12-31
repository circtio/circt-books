require_relative '10_table'
require_relative '16_core'
require_relative '11_path'

paths = Paths.new(PLANS[Core])
{'F' => 'cpu__d_inst', 'F, where next' => 'cpu__fetch__pc', 'D' => 'cpu__x_a', 'X' => 'cpu__m_result',
 'M' => 'cpu__w_value'}.each do |stage, register|
  puts "#{stage.ljust(14)} #{paths.to(register)[0]} gates"
end
name, gates, way = paths.longest
puts "the longest: #{gates} gates, to #{name}"
puts way.map(&:first).join(' > ')
