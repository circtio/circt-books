require_relative '../labs/36_watch'

# When does the kernel leave M, and when does a program do its first
# instruction? How many traps are there until the dollar sign?
computer = xv6
modes = {3 => 0}
traps = Hash.new(0)
said = +''
until said.end_with?('$ ')
  watch(computer, 2000) do |at|
    modes[computer.inside('csr__mode')] ||= computer.ticks
    traps[STARTS[at]] += 1 if %w[kerneltrap usertrap].include?(STARTS[at])
  end
  said << computer.news
  # While the memory is being filled there's nothing to see.
  computer.go(3_500_000) if computer.ticks.between?(10_000, 30_000)
end
puts "S from tick #{modes[1]}, U from tick #{modes[0]}, $ at #{computer.ticks}"
puts "traps from the kernel: #{traps['kerneltrap']}, from programs: #{traps['usertrap']}"
