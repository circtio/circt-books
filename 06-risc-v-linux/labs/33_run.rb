require_relative '21_desk'
require_relative '33_board'
require_relative '10_c'

%w[primes sort matrix].each do |name|
  %w[rv32im rv32imc].each do |march|
    bytes = program("#{name}-serial", march: march, from: %w[start.S serial.c tools.c divide.c])
    computer = Computer.new(Board, {0x8000_0000 => bytes}).run
    printf "%-7s %-8s %5d bytes, %6d ticks\n", name, march, bytes.length, computer.ticks
  end
end
