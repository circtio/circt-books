require_relative '18_desk'
require_relative '10_c'

# Run the three programs on a board, and count
def measure(type)
  %w[primes sort matrix].each do |name|
    desk = Desk.new(type, program(name, march: 'rv32im'), start: 0x8000_0000).run
    printf "%-7s %6d ticks, %5.2f for each instruction\n", name, desk.ticks, desk.ticks_each
  end
end

if $PROGRAM_NAME == __FILE__
  require_relative '18_board'
  measure(Board)
end
