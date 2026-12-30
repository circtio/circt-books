require_relative 'disk'
require File.expand_path('examples/apple2/utilities/runners/ruby_runner')

SYMBOLS = %w[
  96 97 9A 9B 9D 9E 9F A6 A7 AB AC AD AE AF B2 B3
  B4 B5 B6 B7 B9 BA BB BC BD BE BF CB CD CE CF D3
  D6 D7 D9 DA DB DC DD DE DF E5 E6 E7 E9 EA EB EC
  ED EE EF F2 F3 F4 F5 F6 F7 F9 FA FB FC FD FE FF
].map(&:hex).freeze
INVERSE = SYMBOLS.each_with_index.to_h.freeze

def recover(record)
  raise 'address sync' unless record[16, 3] == [0xd5, 0xaa, 0x96]
  header = record[19, 8].each_slice(2).map do |hi, lo|
    ((hi & 0x55) << 1) | (lo & 0x55)
  end
  raise 'address check' unless header.reduce(:^).zero?
  raise 'data sync' unless record[38, 3] == [0xd5, 0xaa, 0xad]
  previous = 0
  raw = record[41, 343].map { |byte| previous ^= INVERSE.fetch(byte) }
  raise 'data check' unless raw.pop == 0
  bytes = 256.times.map do |i|
    pair = (raw[i % 86] >> (2 * (i / 86))) & 3
    (raw[86 + i] << 2) | (pair[0] << 1) | pair[1]
  end
  [header, bytes]
end

if __FILE__ == $PROGRAM_NAME
  runner = Apple::RubyRunner.new
  source = Array.new(143_360) do |i|
    ((i >> 12) * 31 + ((i >> 8) & 15) * 7 + (i & 255) * 37) & 255
  end
  tracks = runner.send(:encode_disk, source)
  raise 'tracks' unless tracks.size == 35 && tracks.all? { |t| t.size == 6656 }
  order = [0, 7, 14, 6, 13, 5, 12, 4, 11, 3, 10, 2, 9, 1, 8, 15]
  checks = 0
  tracks.each_with_index do |track, n|
    16.times do |sector|
      header, bytes = recover(track[403 * sector, 403])
      raise 'label' unless header.first(3) == [254, n, sector]
      start = n * 4096 + order[sector] * 256
      raise 'payload' unless bytes == source[start, 256]
      checks += 1
    end
    raise 'padding' unless track.last(208).uniq == [0xff]
  end
  puts "Recovered #{checks} sectors"
  broken = tracks.first.first(403)
  broken[41] = SYMBOLS[INVERSE.fetch(broken[41]) ^ 1]
  begin
    recover(broken)
    raise 'missed corruption'
  rescue RuntimeError => error
    raise unless error.message == 'data check'
    puts 'Rejected a modified symbol'
  end

  disk = disk_unit
  disk.load_track(17, tracks[17])
  stream = 37.times.map { access(disk, 0xc0ec) }
  pairs = stream.each_slice(2).to_a
  raise 'controller' unless pairs.map(&:first) == tracks[17].first(19)
  puts pairs.last(3).map { |p| '%02X' % p.first }.join(' ')
end
