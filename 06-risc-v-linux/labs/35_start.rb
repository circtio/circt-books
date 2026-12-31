require_relative '36_watch'

# Which functions run in which order when xv6 starts? Each one is only
# written down the first time.
computer = xv6
seen = {}
note = lambda do |at|
  name = STARTS[at]
  next if name.nil? || seen[name]

  seen[name] = true
  printf "%8d ticks  %s\n", computer.ticks, name
end
watch(computer, 60_000, &note)

# Now all the memory is being filled, and that takes a while.
computer.go(10_000) while %w[memset kfree acquire release push_off pop_off holding mycpu cpuid freerange]
                          .include?(function(computer.look(:done_pc)))
puts '...'
watch(computer, 500_000, &note)
