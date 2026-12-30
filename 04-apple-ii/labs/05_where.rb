# In which box does each line of letters begin?
def line_starts(first = 0x0400)
  24.times.map { |row| first + row % 8 * 128 + row / 8 * 40 }
end

if $PROGRAM_NAME == __FILE__
  line_starts.each_slice(8).with_index do |starts, band|
    puts "lines #{band * 8} to #{band * 8 + 7}: " +
         starts.map { |start| format('%04X', start) }.join(' ')
  end
  used = line_starts.flat_map { |start| (start...start + 40).to_a }
  raise 'two lines share a box' if used.uniq.length != 960

  left = (0x0400..0x07ff).to_a - used
  puts "#{left.length} boxes are left over, the first at " \
       "#{format('%04X', left.first)}"
end
