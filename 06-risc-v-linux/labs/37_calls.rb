require_relative '36_watch'

# Their numbers begin with 1. Behind each name: how many things it's given
CALLS = {
  'fork' => 0, 'exit' => 1, 'wait' => 1, 'pipe' => 1, 'read' => 3, 'kill' => 1, 'exec' => 2,
  'fstat' => 2, 'chdir' => 1, 'dup' => 1, 'getpid' => 0, 'sbrk' => 1, 'sleep' => 1, 'uptime' => 0,
  'open' => 2, 'write' => 3, 'mknod' => 3, 'unlink' => 1, 'link' => 2, 'mkdir' => 1, 'close' => 1
}.to_a

computer = xv6
wait_for(computer, '$ ')
computer.type("echo hi\n")

# Every program has its own table of pages, so that's how we tell them
# apart: A is the first one that asks, B the second.
names = {}
waiting = {}
began = computer.ticks
watch(computer, 6_000_000) do |at|
  x = computer.x
  who = computer.inside('csr__root')
  if at.nil? && computer.inside('csr__scause') == 8 && computer.inside('csr__mode') == 1
    names[who] ||= ('A'.ord + names.length).chr
    name, things = CALLS[x[17] - 1]
    printf "%8d  %s: %s(%s)\n", computer.ticks - began, names[who], name,
           x[10, things].map { |v| v > 9999 ? format('%x', v) : v }.join(', ')
    waiting[who] = name
  elsif at && waiting[who] && computer.inside('csr__mode') == 0
    printf "%8d  %s: %s gives %d\n", computer.ticks - began, names[who], waiting[who],
           [x[10]].pack('L').unpack1('l')
    waiting.delete(who)
  end
end
puts computer.news
