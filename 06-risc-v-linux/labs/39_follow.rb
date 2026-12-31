require_relative '36_watch'

# What happens between a key and the answer? These functions tell the
# story. If one is called again and again, it's written down once.
STORY = %w[consoleintr wakeup scheduler swtch sys_read sys_fork uvmcopy sys_wait sys_exec
           virtio_disk_rw virtio_disk_intr sys_write consolewrite uartputc sys_exit uvmunmap
           sys_sbrk usertrap devintr clockintr]

computer = xv6
wait_for(computer, '$ ')
computer.type('echo hi')
computer.go(100_000)
computer.type("\n")
began = computer.ticks
last = nil
times = 0
finish = -> { puts(times > 1 ? "  (#{times} times)" : '') if last }
watch(computer, 5_000_000) do |at|
  name = at && STARTS[at]
  next unless STORY.include?(name)

  if name == last
    times += 1
  else
    finish.call
    print format('%8d  %-17s', computer.ticks - began, name)
    last = name
    times = 1
  end
end
finish.call
puts computer.news
