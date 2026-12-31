require_relative '35_xv6'

computer = xv6
puts wait_for(computer, '$ ')
puts "[#{computer.ticks / 1000} thousand ticks, #{computer.look(:count) / 1000} thousand instructions]"
computer.type("ls\n")
puts wait_for(computer, "\n$ ")
puts "[#{computer.ticks / 1000} thousand ticks]"
