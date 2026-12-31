require_relative '10_table'
require_relative '08_cpu'
require_relative '11_path'

paths = Paths.new(PLANS[Cpu])
name, gates, way = paths.longest
puts "#{gates} gates, one after another, on the way to #{name}"
before = nil
way.each do |wire, so_far|
  puts "#{so_far.to_s.rjust(5)}  #{wire}" if so_far != before
  before = so_far
end
