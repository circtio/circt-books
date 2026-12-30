require_relative '../labs/15_plans'
require_relative '../labs/09_chart'

# How long are the plans?
lengths = PLANS.each_with_index.select { |plan, _| plan }.map { |plan, code| [plan.length, code] }
lengths.group_by(&:first).sort.each { |length, all| puts "#{length} cycles: #{all.length}" }
longest = lengths.select { |length, _| length == 6 }.map { |_, code| NAMES[code] }
puts "the longest: #{longest.join(', ')}"

# And which columns never say anything else than their first word?
COLUMNS.each do |column, words|
  used = PLANS.compact.flatten.map { |step| step.fetch(column, words[0]) }
  puts format('%-7s used in %3d of %d steps', column, used.count { |w| w != words[0] }, used.length)
end
