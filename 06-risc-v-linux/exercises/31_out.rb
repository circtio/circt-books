require_relative '../labs/21_desk'
require_relative '../labs/31_board'
require_relative '../labs/10_c'
require_relative '../labs/09_change'

# A wire that's ten times as slow. The counters for a bit get longer.
slowly = lambda do |file, name|
  text = File.read("#{__dir__}/../labs/#{file}")[/^class #{name} .*?^end$/m]
             .sub(/BIT = \S+/, 'BIT = 160').sub("class #{name}", "class Slow#{name}")
             .gsub('width: 5)', 'width: 8)').gsub('in_time: 5', 'in_time: 8')
             .gsub('out_time: 4', 'out_time: 8').gsub('loads | step, lit(0, width: 4)', 'loads | step, lit(0, width: 8)')
  eval(text)
end
slowly.('22_serial.rb', 'Serial')
slowly.('22_terminal.rb', 'Terminal')
change('31_board.rb', 'Board', 'SlowBoard', {':serial, Serial,' => ':serial, SlowSerial,',
                                             ':terminal, Terminal,' => ':terminal, SlowTerminal,'})

from = %w[machine.S switch_s.S serial.c tools.c divide.c]
[Board, SlowBoard].each do |type|
  puts type == Board ? '16 ticks for a bit' : '160 ticks for a bit'
  [0, 1].each do |later|
    bytes = program("../../exercises/31_out-#{later}", "-DLATER=#{later}", march: 'rv32im_zicsr', from: from)
    computer = Computer.new(type, {0x8000_0000 => bytes}).run
    text = computer.go(60_000).news
    puts format('  %-12s %7d ticks, %s', later == 1 ? 'with a list' : 'waiting', computer.ticks - 60_000, text.lines.last)
  end
end
