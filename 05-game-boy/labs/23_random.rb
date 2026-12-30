require_relative '07_letters'
require_relative '22_picture'
require_relative '23_expected'

# Scenes that nobody would draw: everything at random
desk = Pocket.new(Stage)
seeds = (ARGV[0] || 40).to_i
seeds.times do |seed|
  random = Random.new(seed)
  byte = -> { random.rand(256) }
  video = seed.even? ? Array.new(8192) { byte.() } : window_memory(['WINDOW'])
  near = random.rand(100)
  oam = Array.new(40) do
    [near + random.rand(60), random.rand(3) == 0 ? random.rand(176) : 8 * random.rand(22), byte.(), byte.()]
  end.flatten
  registers = {control: 0x81 + byte.() % 64 * 2, scy: byte.(), scx: byte.(), wy: random.rand(160),
               wx: random.rand(180), bgp: byte.(), obp0: byte.(), obp1: byte.()}
  halves = [0, 1].map { |i| oam.each_slice(2).map { |pair| pair[i] } }
  desk.switch_on({video__bytes: video, even__bytes: halves[0], odd__bytes: halves[1]}, registers)
  desk.pictures(2)
  should = Expected.new(video, oam, registers).rows
  next if desk.rows == should

  y = desk.rows.zip(should).index { |a, b| a != b }
  x = desk.rows[y].zip(should[y]).index { |a, b| a != b }
  puts "seed #{seed}: first difference at #{x}, #{y}: #{desk.rows[y][x]}, not #{should[y][x]}  #{registers}"
end
puts "#{seeds} scenes compared"
