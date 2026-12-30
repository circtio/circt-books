require_relative '17_hops'

COLUMNS = 80
ROWS = 24
XS = Array.new(COLUMNS) { |n| (-8 + 12.0 * n / 79).round }
YS = Array.new(ROWS) { |n| (-4.8 + 9.6 * n / 23).round }
CLASSES = Array.new(256) { |n| n < 16 ? 2 : (n <= 64 ? 1 : 0) }

def picture
  YS.map do |cy|
    XS.map { |cx| hops(cx, cy) == LIMIT ? '.' : '#' }.join
  end
end

if $PROGRAM_NAME == __FILE__
  puts "columns #{XS.uniq.join(' ')}", "rows #{YS.uniq.join(' ')}"
  puts picture
  letters = picture.join
  puts "#{letters.count('#')} hashes, #{letters.count('.')} dots"
end
