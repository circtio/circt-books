require_relative '24_board'
require_relative '23_format'
require_relative '16_tint'
require_relative '12_typing'

# Our machine with somebody else's ROM, card and disk. Give the names of
# three files: 12K for D000 to FFFF, 256 bytes for C600, and a disk with
# 35 tracks of 16 sectors as a file of 143,360 bytes.
rom, card, disk, seconds = ARGV
unless disk
  puts 'usage: 28_stranger.rb ROM CARD DISK [SECONDS]'
  exit
end

# Such files have the sectors of a track in the order in which the
# system of 1980 numbered them.
NUMBERED = [0, 7, 14, 6, 13, 5, 12, 4, 11, 3, 10, 2, 9, 1, 8, 15]

pages = File.binread(disk).bytes.each_slice(256).to_a
sectors = {}
35.times do |track|
  16.times do |sector|
    sectors[[track, sector]] = pages[track * 16 + NUMBERED[sector]]
  end
end

desk = Desk.new(AppleII, {
  rom__bytes: File.binread(rom).bytes.last(12_288),
  disk__program: File.binread(card).bytes,
  drive__surface: disk_of(sectors)
}, KEYS_UP)
(1..(seconds || 10).to_i).each do |second|
  desk.pictures(60)
  puts "second #{second}, half track #{desk.look(:drive__half_track)}"
  desk.save(format('28_stranger_%02d', second))
end
