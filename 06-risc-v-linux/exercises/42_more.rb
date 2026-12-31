require_relative '../labs/42_linux'

# Where does Linux spend its time between 45 and 68 million ticks? And
# what do some more commands say? It takes ten minutes to get there.
NAMES = File.readlines(File.join(IMAGES, 'linux_kernel.nm')).map(&:split)
            .select { |_, kind, _| %w[t T].include?(kind) }
            .map { |at, _, name| [at.to_i(16), name] }.sort
def where(pc) = pc < 0xc000_0000 ? 'the programs' : NAMES[NAMES.bsearch_index { |at, _| at > pc }.to_i - 1][1]

computer = linux
computer.go(100_000) until computer.ticks >= 45_000_000
computer.news
seen = Hash.new(0)
while computer.ticks < 68_000_000
  computer.go(1009)
  seen[where(computer.look(:done_pc))] += 1
end
all = seen.values.sum
seen.max_by(6) { |_, n| n }.each { |name, n| puts format('  %4.1f%%  %s', 100.0 * n / all, name) }
$stdout.flush

wait = lambda do
  said = +''
  said << computer.go(100_000).news until said.end_with?('/ # ')
  computer.go(500_000)                  # the shell isn't listening yet
  said
end
wait.call
['ls /', 'mount -t proc proc /proc', 'cat /proc/cpuinfo', 'cat /proc/interrupts', 'uname -a', 'ls /bin'].each do |command|
  computer.type("#{command}\n")
  puts "/ # #{wait.call.delete("\r").delete_suffix('/ # ')}"
  $stdout.flush
end
