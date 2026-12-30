# How bytes are written on a disk. This is ordinary Ruby: it makes the
# 35 tracks that our drive turns under its head.

# A byte may go on the disk if it begins with a 1, has never more than
# two zeros in a row, that only once, and two ones side by side
# somewhere after the first bit.
def fit_for_disk?(byte)
  bits = format('%08b', byte)
  bits[0] == '1' && !bits.include?('000') &&
    bits.scan(/00/).length <= 1 && bits[1..].include?('11')
end

CODES = (0..255).select { |byte| fit_for_disk?(byte) }

def bits_of(bytes) = bytes.map { |byte| format('%08b', byte) }.join

# FF with two more zeros, so that the card can find its place
def gap(count) = '1111111100' * count

# One byte as two, each with every other bit
def in_halves(byte) = [byte >> 1 | 0xaa, byte | 0xaa]

# 256 bytes as 343: 86 with the low bits of three bytes each, 256 with
# the high six bits, and one to check. Each is mixed with the one before.
def in_sixes(data)
  low = Array.new(86, 0)
  data.each_with_index do |byte, i|
    pair = (byte & 1) << 1 | byte >> 1 & 1
    low[i % 86] |= pair << 2 * (i / 86)
  end
  sixes = low + data.map { |byte| byte >> 2 }
  before = [0, *sixes]
  [*sixes, 0].zip(before).map { |six, last| CODES[six ^ last] }
end

VOLUME = 254
TAIL = [0xde, 0xaa, 0xeb]

def sector_bits(track, sector, data)
  address = [VOLUME, track, sector, VOLUME ^ track ^ sector]
  bits_of([0xd5, 0xaa, 0x96] + address.flat_map { |n| in_halves(n) } + TAIL) +
    gap(6) + bits_of([0xd5, 0xaa, 0xad] + in_sixes(data) + TAIL) + gap(14)
end

TRACK_BITS = 50_000

# sectors is a hash: [track, sector] => 256 bytes. order says in which
# order the sectors stand on each track.
def disk_of(sectors, order = (0..15).to_a)
  empty = Array.new(256, 0)
  35.times.flat_map do |track|
    bits = order.map do |sector|
      sector_bits(track, sector, sectors.fetch([track, sector], empty))
    end.join
    bits = gap((TRACK_BITS - bits.length) / 10) + bits
    raise 'too much for one track' if bits.length > TRACK_BITS

    [bits.ljust(8 * 8192, '1')].pack('B*').bytes
  end
end
