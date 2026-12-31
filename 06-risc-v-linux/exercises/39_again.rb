require_relative '../labs/36_watch'

computer = xv6
wait_for(computer, '$ ')
3.times do
  blocks = computer.inside_disk(:count)
  began = computer.ticks
  computer.type("echo hi\n")
  said = +''
  said << computer.go(1000).news until said.end_with?("\n$ ")
  puts "#{(computer.ticks - began) / 1000} thousand ticks, #{computer.inside_disk(:count) - blocks} blocks from the disk"
end
