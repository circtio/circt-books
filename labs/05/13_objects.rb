require_relative '12_maps'

def object(screen, slot, x:, y: 17, tile: 1, flags: 0)
  raise 'no OAM grant' unless screen.get_output(:oam_cpu_allow) == 1
  [y, x, tile, flags].each_with_index do |value, i|
    edge(screen, oam_select: 1, wr: 1, addr: 4 * slot + i, byte: value)
  end
  drive(screen, wr: 0, oam_select: 0)
end

def scene(screen, control: 0x93)
  register(screen, 0x47, 0xe4)
  register(screen, 0x48, 0xe4)
  register(screen, 0x49, 0xe8)
  register(screen, 0x40, control)
  scan(screen, 453)
  line(screen)
end

if $PROGRAM_NAME == __FILE__
  mono = panel
  preload(mono, 2, [0x55, 0])
  preload(mono, 16, [0xff, 0])
  object(mono, 0, x: 8, flags: 0x90)
  raise 'priority' unless scene(mono) == [2, 1] * 4 + [0, 1] * 76

  tall = panel
  preload(tall, 62, [0x05, 0x03])
  object(tall, 0, x: 3, tile: 2, flags: 0x40)
  expected = [1, 2, 3] + [0] * 157
  raise 'clip' unless scene(tall, control: 0x97) == expected

  # Earlier OAM index starts four pixels to the right.
  [0, 1].each do |color|
    ppu = panel(color: color)
    preload(ppu, 16, [0xff, 0])
    preload(ppu, 32, [0, 0xff])
    object(ppu, 0, x: 12, tile: 2)
    object(ppu, 1, x: 8, tile: 1)
    split = color == 0 ? 8 : 4
    expected = [1] * split + [2] * (12 - split) + [0] * 148
    raise "rank #{color}" unless scene(ppu) == expected
  end
end
