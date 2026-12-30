require_relative 'board'
code = [
  0x2c, 0xe9, 0xc0, # 0200 BIT $C0E9
  0xa2, 0x00,       # 0203 LDX #0
  0xad, 0xec, 0xc0, # 0205 LDA $C0EC
  0x10, 0xfb,       # 0208 BPL $0205
  0x9d, 0x00, 0x03, # 020A STA $0300,X
  0xe8,             # 020D INX
  0xe0, 0x03,       # 020E CPX #3
  0xd0, 0xf3,       # 0210 BNE $0205
  0x2c, 0xe8, 0xc0, # 0212 BIT $C0E8
  0x4c, 0x15, 0x02  # 0215 JMP $0215
]
lab = AppleBench.new(code)
lab.board.load_disk_track(17, [0xff, 0xd5, 0xaa, 0x96, 0xb7])
d = lab.board.disk_controller
old = nil
lab.run(1350) do |t, b|
  state = [probe(d, :track_byte_addr), d.get_output(:d_out),
           b.get_output(:a_debug)]
  if state != old
    puts format('%4d pos %2d disk %02X A %02X', t, *state)
    old = state
  end
end
data = lab.memory[0x300, 3]
puts data.map { |v| '%02X' % v }.join(' ')
raise 'motor' unless d.get_output(:d1_active) == 0
raise 'header' unless data == [0xd5, 0xaa, 0x96]
