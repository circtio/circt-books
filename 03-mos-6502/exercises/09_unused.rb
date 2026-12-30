require_relative '../labs/03_chart'

unused = (0..255).reject { |byte| MEANING.key?(byte) }
%w[00 01 10 11].each do |family|
  mine = unused.select { |byte| format('%08b', byte)[6, 2] == family }
  puts "#{family}: #{mine.length}"
end
