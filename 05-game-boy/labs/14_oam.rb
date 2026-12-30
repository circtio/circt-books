require_relative '13_objects'

ppu = panel
preload(ppu, 16, [0xff, 0xff])
image = [17, 10, 1, 0]
39.times { |n| image.concat([0, n + 1, 3 * n, 255 - n]) }

register(ppu, 0x46, 0xd3)
9.times { edge(ppu, dma_data: 0xff) }
raise 'prelude' unless ppu.get_output(:dma_addr) == 0xd302
register(ppu, 0x46, 0xc0)
640.times do |t|
  if t == 39
    3.times { edge(ppu, cpu: 0, dma_data: 0xee) }
    drive(ppu, cpu: 1)
  end
  active, address, allow = read(ppu, :dma_rd, :dma_addr, :oam_cpu_allow)
  i = t / 4
  raise "slot #{t}" unless [active, address, allow] == [1, 0xc000 + i, 0]
  # Only phase three supplies a good byte.
  edge(ppu, dma_data: t % 4 == 3 ? image.fetch(i) : 0xaa)
end
raise 'release' unless read(ppu, :dma_rd, :oam_cpu_allow) == [0, 1]
image.each_with_index do |value, i|
  drive(ppu, oam_select: 1, addr: i)
  raise "OAM #{i}" unless ppu.get_output(:cpu_do) == value
end
drive(ppu, oam_select: 0)
expected = [0] * 2 + [3] * 8 + [0] * 150
raise 'object position' unless scene(ppu) == expected
puts '160 bytes verified, first object at columns 2 through 9'
