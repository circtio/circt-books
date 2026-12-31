require_relative '../labs/38_disk'

# Pull the plug after so many blocks have been written, and switch on
# again. The disk keeps what it has, and everything else is lost.
class Computer
  def again(memory)
    @s.runner_load_memory(memory + [0] * (0x10_0000 - memory.length), 0)
    @keys = @read = 0
    set(:typed, 0)
    switch_on(MEMORY)
  end
end

KERNEL = smaller(File.binread(File.join(IMAGES, 'xv6_kernel.bin')).bytes)
at = Integer(ARGV[0] || 4)
computer = xv6
disk = ->(name) { computer.inside_disk(name) }
wait_for(computer, '$ ')
computer.type("echo hello > new\n")
written = 0
count = disk[:count]
until written == at
  computer.go(100)
  next if disk[:count] == count

  count = disk[:count]
  written += 1 if disk[:writes] == 1
end
puts "the plug was pulled after #{written} blocks"
computer.again(KERNEL)
wait_for(computer, '$ ')
computer.type("cat new\n")
puts "$ #{wait_for(computer, '$ ').delete_suffix('$ ')}"
