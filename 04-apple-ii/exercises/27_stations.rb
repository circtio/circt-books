require_relative '../labs/27_disk'

disk = starting_disk(game_bytes(speed: 40), place: 0x0c00)
if ARGV[0] == 'spoil'
  # One bit in the data of sector 1, and one in its sync bytes
  marks = disk.first(6250).pack('C*').unpack1('B*')
  address = bits_of([0xd5, 0xaa, 0x96] + [VOLUME, 0, 1].flat_map { |n| in_halves(n) })
  start = marks.index(address)
  place = ARGV[1] == 'sync' ? start - 45 : start + 1500
  disk[place / 8] ^= 128 >> place % 8
end
desk = Desk.new(AppleII, {rom__bytes: WHOLE_BYTES, disk__program: boot_card,
                          drive__surface: disk}, KEYS_UP)
stations = {
  'the program on the card begins' => ->(pc) { pc.between?(0xc600, 0xc6ff) },
  'the head is on track 0' => ->(_) { desk.look(:drive__half_track) == 0 },
  'the table is ready, reading' => ->(pc) { pc.between?(0xc680, 0xc6ff) },
  'the loader begins' => ->(pc) { pc.between?(0x0801, 0x08ff) },
  'the game begins' => ->(pc) { pc.between?(0x0c00, 0x0e00) },
  'blocks instead of text' => ->(_) { desk.look(:switches__text) == 0 },
  'the motor stops' => ->(_) { desk.look(:disk__motor) == 0 }
}
time = 0
stations.each do |name, here|
  until here.(desk.look(:cpu__pc_out)) || time > 200_000
    desk.run(140)        # ten cycles
    time += 1
  end
  puts format('%6.1f ms  %s', time * 140 / 14_318.18, name)
end
