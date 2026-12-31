require_relative '21_desk'
require_relative '31_board'
require_relative '10_c'

KERNEL = %w[machine.S switch_s.S serial.c tools.c divide.c]
computer = Computer.new(Board, {0x8000_0000 => program('keys', march: 'rv32im_zicsr', from: KERNEL)})
%w[a b c].each do |key|
  computer.go(100_000)
  computer.type(key)
end
computer.go(100_000)
computer.type('q')
computer.run
puts computer.go(5000).news, "#{computer.ticks} ticks"
