require_relative '36_watch'

# Look every 101 ticks: which function is running just now?
def profile(computer, line)
  computer.type(line)
  began = computer.ticks
  count = computer.look(:count)
  seen = Hash.new(0)
  said = +''
  until said.end_with?("\n$ ")
    1000.times do
      computer.go(101)
      at = computer.look(:done_pc)
      seen[at < 0x8000_0000 ? 'the programs' : function(at)] += 1
    end
    said << computer.news
  end
  ticks = computer.ticks - began
  puts "$ #{line}#{ticks / 1000} thousand ticks, " \
       "#{(ticks / (computer.look(:count) - count).to_f).round(2)} for each instruction"
  all = seen.values.sum
  seen.max_by(8) { |_, n| n }.each { |name, n| puts format('  %4.1f%%  %s', 100.0 * n / all, name) }
end

computer = xv6
wait_for(computer, '$ ')
["ls\n", "wc README\n"].each { |line| profile(computer, line) }
