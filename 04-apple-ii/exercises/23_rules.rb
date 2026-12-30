require_relative '../labs/23_format'

old = (128..255).select do |byte|
  !format('%08b', byte).include?('00') && ![0xd5, 0xaa].include?(byte)
end
codes = (256 * 8 / 5.0).ceil + 1
bytes = 3 + 8 + 3 + 3 + codes + 3
puts "#{old.length} good bytes under the old rule"
puts "a sector takes #{codes} codes, #{bytes} bytes with everything"
bits = bytes * 8 + 20 * 10
puts "that's #{bits} bits with the gaps: #{50_000 / bits} sectors on a track"

def check(codes)
  last = 0
  codes.each { |code| last ^= CODES.index(code) || 0 }
  last
end
data = 256.times.map { |i| i * 7 % 256 }
codes = in_sixes(data)
found = codes.length.times.count do |place|
  8.times.all? do |bit|
    spoiled = codes.dup
    spoiled[place] ^= 1 << bit
    !CODES.include?(spoiled[place]) || check(spoiled) != 0
  end
end
puts "one wrong bit: noticed in #{found} places out of #{codes.length}"

# Two codes exchanged
spoiled = codes.dup
spoiled[100], spoiled[101] = spoiled[101], spoiled[100]
puts "two codes exchanged: the check gives #{check(spoiled)}"

good = (0..1023).select do |n|
  bits = format('%010b', n)
  bits[0] == '1' && !bits.include?('000') && !bits.end_with?('00')
end
puts "#{good.length} patterns with ten bits"
