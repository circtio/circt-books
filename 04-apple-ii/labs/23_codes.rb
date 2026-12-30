require_relative '23_format'

puts "#{CODES.length} bytes will do:"
CODES.each_slice(16) do |row|
  puts row.map { |code| format('%02X', code) }.join(' ')
end

puts "track 17 in halves: #{in_halves(17).map { |b| format('%02X', b) }.join(' ')}"
data = 'THE TROUBLE WITH ZEROS'.ljust(256).bytes
sixes = in_sixes(data)
puts "#{data.length} bytes become #{sixes.length}"

# And back again
last = 0
values = sixes.map { |code| last ^= CODES.index(code) }
raise "the check doesn't come out" unless values.last == 0

back = 256.times.map do |i|
  pair = values[i % 86] >> 2 * (i / 86) & 3
  values[86 + i] << 2 | (pair & 1) << 1 | pair >> 1
end
raise 'something is wrong' unless back == data

bits = sector_bits(0, 0, data).length
puts "a sector takes #{bits} bits, and sixteen of them #{16 * bits}"
longest = disk_of({}).first(6250).pack('C*').unpack1('B*').scan(/0+/)
puts "the longest row of zeros on the track is #{longest.map(&:length).max}"
