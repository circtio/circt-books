require_relative '../labs/10_table'
require_relative '../labs/08_cpu'
require_relative '../labs/11_path'

# In an adder in which the carry walks, there are two gates for each place.
%w[+ - < > <= >=].each { |op| COST[op] = ->(w) { 2 * w + 1 } }
name, gates, way = Paths.new(PLANS[Cpu]).longest
puts "#{gates} gates, one after another, on the way to #{name}"
before = nil
way.each do |wire, so_far|
  puts "#{so_far.to_s.rjust(5)}  #{wire}" if so_far != before
  before = so_far
end
