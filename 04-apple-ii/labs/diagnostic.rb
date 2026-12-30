require_relative 'echo'
require_relative 'serial'

code = ECHO.dup
code[20] = 5                   # BNE $021A after the second character
code.concat([
  0xad, 0x60, 0xc0,            # LDA $C060
  0x8d, 0x00, 0x03,            # STA $0300
  0x2c, 0x30, 0xc0,            # BIT $C030
  0xad, 0x00, 0xc6,            # LDA $C600
  0x8d, 0x01, 0x03,            # STA $0301
  0x2c, 0xe9, 0xc0,            # BIT $C0E9
  0xad, 0xec, 0xc0,            # LDA $C0EC
  0x8d, 0x02, 0x03,            # STA $0302
  0x2c, 0xe8, 0xc0,            # BIT $C0E8
  0x2c, 0x30, 0xc0,            # BIT $C030
  0x4c, 0x38, 0x02             # JMP $0238
])
lab = AppleBench.new(code)
b = lab.board
b.set_input(:gameport, 1)
b.load_disk_boot_rom([0xa9, 0x35])
b.load_disk_track(17, (0xd5..0xef).to_a)
d = b.disk_controller
events = scans(0x1c, 0x32)
addresses = [0xc600, 0xc0e9, 0xc0ec, 0xc0e8]
seen = {}
edges = []
1.upto(2150) do |tick|
  send_pins(b, events, tick)
  lab.cycle
  addr, rom, device, sound = outs(b, :ram_addr, :io_select,
                                   :device_select, :speaker)
  if (1960..1976).cover?(tick)
    puts format("%d pos %d disk %02X in %02X A %02X", tick,
                probe(d, :track_byte_addr), d.get_output(:d_out),
                probe(b, :cpu_din), b.get_output(:a_debug))
  end
  if addresses.include?(addr) && !seen.key?(addr)
    seen[addr] = [rom, device]
    puts format('%4d %04X %02X %02X pos %d data %02X',
                tick, addr, rom, device, probe(d, :track_byte_addr),
                d.get_output(:d_out))
  end
  state = [sound, d.get_output(:d1_active)]
  edges << [tick, *state] if edges.empty? || edges.last.drop(1) != state
end
p edges
puts lab.memory[0x300, 3].map { |v| '%02X' % v }.join(' ')
raise 'selects' unless seen.values_at(*addresses) == [[64, 0]] + [[0, 64]] * 3
raise 'controls' unless edges.map { |row| row.drop(1) } ==
                        [[0, 0], [1, 0], [1, 1], [1, 0], [0, 0]]
raise 'diagnostic bytes' unless lab.memory[0x300, 3] == [0x80, 0xa9, 0]
