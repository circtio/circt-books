require_relative '../labs/36_watch'

# Behind the lock of kmem there's the address of the first free page.
# Each free page has the address of the next in its first word. When xv6
# has been waiting for a while, the list has been written back to the
# chips. While something's going on, we count who takes and who gives.
KMEM = File.readlines(File.join(IMAGES, 'xv6_kernel.nm'))
           .map(&:split).find { |_, _, name| name == 'kmem' }[0].to_i(16)

def free_pages(computer)
  computer.go(300_000)
  count = 0
  page = computer.word(KMEM + 12)
  while page != 0
    count += 1
    page = computer.word(page)
  end
  count
end

# How many pages have been taken and given back in this time?
def taken(computer, ticks)
  calls = Hash.new(0)
  watch(computer, ticks) { |at| calls[STARTS[at]] += 1 if at && STARTS[at] }
  calls.values_at('kalloc', 'kfree')
end

computer = xv6
wait_for(computer, '$ ')
free = free_pages(computer)
puts "the shell waits: #{free} pages are free"
computer.type("cat\n")
out, back = taken(computer, 3_000_000)
puts "cat has started: #{out} taken, #{back} given back, #{free -= out - back} are free"
computer.type("\x04")                     # the end of the input: cat is finished
out, back = taken(computer, 1_500_000)
puts "cat is finished: #{out} taken, #{back} given back, #{free - out + back} are free"
