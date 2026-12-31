require_relative '../labs/36_watch'

computer = xv6
seen = Hash.new(0)
said = +''
until said.end_with?('$ ')
  1000.times do
    computer.go(101)
    at = computer.look(:done_pc)
    seen[at < 0x8000_0000 ? 'the programs' : function(at)] += 1
  end
  said << computer.news
end
all = seen.values.sum
puts "#{computer.ticks / 1000} thousand ticks"
seen.max_by(8) { |_, n| n }.each { |name, n| puts format('  %4.1f%%  %s', 100.0 * n / all, name) }
