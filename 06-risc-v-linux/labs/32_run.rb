require_relative '21_desk'
require_relative '32_board'
require_relative '10_c'

KERNEL = %w[machine.S switch_s.S serial.c tools.c divide.c]
%w[simple at_once with_a_lock].each do |way|
  bytes = program("lock-#{way}", "-DWAY=#{way}", march: 'rv32ima_zicsr', from: KERNEL)
  computer = Computer.new(Board, {0x8000_0000 => bytes})
  computer.run
  printf "%-12s %5d  %7d ticks\n", way, computer.go(5000).news, computer.ticks
end
