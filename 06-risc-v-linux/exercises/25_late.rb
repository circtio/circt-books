require_relative '../labs/21_desk'
require_relative '../labs/25_board'
require_relative '../labs/10_c'

from = %w[start.S serial.c tools.c divide.c]
bytes = program('clock', march: 'rv32im_zicsr', from: from)
computer = Computer.new(Board, {0x8000_0000 => bytes})

# From the tick in which the wire rises to the first instruction of the
# handler that's done
waits = []
since = nil
until computer.look(:stopped) == 1
  rings = computer.look(:timer__time) >= computer.look(:timer__alarm)
  since ||= computer.ticks if rings && computer.inside(:csr__mie) == 1
  if since && computer.look(:done) == 1 && computer.look(:done_pc) == computer.inside(:csr__mtvec)
    waits << computer.ticks - since
    since = nil
  end
  computer.tick
end
puts "#{waits.length} calls: #{waits.min} to #{waits.max} ticks, #{(waits.sum / waits.length.to_f).round(1)} on average"
puts waits.tally.sort.map { |ticks, times| "#{ticks}: #{times}" }.join('  ')
