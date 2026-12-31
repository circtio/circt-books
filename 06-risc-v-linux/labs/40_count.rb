require_relative '36_watch'

# How often is each function called during one command? We have to look at
# every single tick, so this takes about ten minutes.
computer = xv6
wait_for(computer, '$ ')
computer.type("ls\n")
calls = Hash.new(0)
said = +''
until said.end_with?("\n$ ")
  watch(computer, 100_000) { |at| calls[STARTS[at]] += 1 if at && STARTS[at] }
  said << computer.news
end
%w[acquire release holding push_off pop_off mycpu wakeup releasesleep brelse sys_write].each do |name|
  puts format('%7d  %s', calls[name], name)
end
