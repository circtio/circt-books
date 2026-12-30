require_relative '12_maps'

screen = panel(color: 1)
preload(screen, 0x1800, [0x6a], bank: 1)
preload(screen, 14, [2], bank: 1)

# Write two bytes per RGB555 entry using index auto-increment.
[[0, 0x001f], [8, 0x03e0], [9, 0x7c00]].each do |entry, rgb|
  register(screen, 0x68, 0x80 | (entry << 1))
  register(screen, 0x69, rgb & 0xff)
  register(screen, 0x69, rgb >> 8)
end
register(screen, 0x40, 0x91)
pixels = line(screen, startup: true, signal: :lcd_data)
tile = [0x03e0] * 8
tile[1] = 0x7c00
raise 'RGB' unless pixels == tile + [0x001f] * 152

def peek_reg(screen, addr)
  drive(screen, reg_select: 1, addr: addr)
  value = screen.get_output(:cpu_do)
  drive(screen, reg_select: 0)
  value
end

register(screen, 0x68, 0x80)
scan(screen, 100)
raise 'mode' unless screen.get_output(:mode) == 3
register(screen, 0x69, 0xaa)
raise 'index' unless peek_reg(screen, 0x68) == 0xc1
raise 'blocked' unless peek_reg(screen, 0x69) == 0xff
scan(screen, 200)
register(screen, 0x68, 0)
raise 'stored' unless peek_reg(screen, 0x69) == 0x1f
puts 'Flip, bank, palette and write exclusion passed.'
