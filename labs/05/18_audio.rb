require_relative '18_dac'

def write_audio(sound, offset, byte)
  edge(sound, s1_addr: offset, s1_writedata: byte, s1_write: 1, s1_read: 0)
  edge(sound, s1_write: 0)
end

def read_audio(sound, offset)
  drive(sound, s1_addr: offset, s1_read: 1)
  sound.get_output(:s1_readdata)
end

sound = wire_up(GB::Sound, ce: 1, is_gbc: 1, remove_pops: 0)
edge(sound, reset: 1)
drive(sound, reset: 0)
write_audio(sound, 0x02, 0xf0)
raise 'off' unless read_audio(sound, 2) == 0
write_audio(sound, 0x20, 0x6b)
raise 'wave' unless read_audio(sound, 0x20) == 0x6b

[[0x16, 0x80], [0x14, 0x72], [0x15, 0x11], [1, 0x80],
 [2, 0xf0], [3, 0xff], [4, 0x87]].each do |offset, byte|
  write_audio(sound, offset, byte)
end
trace = []
128.times do |tick|
  status = read_audio(sound, 0x16)
  pcm = read_audio(sound, 0x66)
  l, r = read(sound, :snd_left, :snd_right).map { |v| signed(v, 16) }
  row = [status, pcm, l, r]
  trace << [tick, row] if trace.empty? || trace.last[1] != row
  edge(sound)
end
expected = [
  [0,  [0xf0,  0,  1792,  672]], [19, [0xf1,  0,  1792,  672]],
  [58, [0xf1, 15,  1792,  672]], [59, [0xf1, 15, -2048, -768]],
  [90, [0xf1,  0, -2048, -768]], [91, [0xf1,  0,  1792,  672]]
]
raise trace.inspect unless trace.first(6) == expected
trace.first(6).each { |t, row| printf "%3d %02X %2d %6d %5d\n", t, *row }

# Trigger channels 2, 3 and 4 with their converters enabled.
[[7, 0x90], [9, 0x80], [10, 0x80], [12, 0x20], [14, 0x80],
 [17, 0x80], [19, 0x80]].each do |offset, byte|
  write_audio(sound, offset, byte)
end
32.times { edge(sound) }
raise 'channels' unless read_audio(sound, 0x16) == 0xff
write_audio(sound, 0x16, 0)
off = [read_audio(sound, 0x16), read_audio(sound, 0x14),
       read_audio(sound, 0x20), *read(sound, :snd_left, :snd_right)]
raise off.inspect unless off == [0x70, 0, 0x6b, 0, 0]
