require_relative '21_desk'
require_relative '21_board'
require_relative '10_c'

%w[hello primes sort matrix].each do |name|
  computer = Computer.new(Board, {0x8000_0000 => program(name, march: 'rv32im')})
  computer.run
  printf "%-22s %6d ticks, %5.2f for each instruction\n", computer.paper.lines.first.chomp,
         computer.ticks, computer.ticks_each
end
