require_relative '../labs/36_watch'

# Which system calls does ls do, and how long do they take? This looks at
# every tick, so it takes about ten minutes.
NAMES = %w[none fork exit wait pipe read kill exec fstat chdir dup getpid sbrk sleep uptime
           open write mknod unlink link mkdir close].freeze

computer = xv6
wait_for(computer, '$ ')
computer.type("ls\n")
calls = Hash.new(0)
time = Hash.new(0)
asked = {}
said = +''
until said.end_with?("\n$ ")
  watch(computer, 100_000) do |at|
    who = computer.inside('csr__root')
    mode = computer.inside('csr__mode')
    if at.nil? && computer.inside('csr__scause') == 8 && mode == 1
      asked[who] = [NAMES[computer.x[17]], computer.ticks]
    elsif at && mode.zero? && asked[who]
      name, since = asked.delete(who)
      calls[name] += 1
      time[name] += computer.ticks - since
    end
  end
  said << computer.news
end
time.sort_by { |_, ticks| -ticks }.each do |name, ticks|
  puts format('%5d  %-6s %6d thousand ticks', calls[name], name, ticks / 1000)
end
