require_relative '02_pins'

lcd = wire_up(GB::LCD, reset: 1, ce: 1, lcd_on: 1,
              pixel_data: (17 << 10) | (8 << 5) | 3, pixel_valid: 0)
edge(lcd)
drive(lcd, reset: 0)
456.times do |x|
  pins = read(lcd, :lcd_de, :lcd_r, :lcd_g, :lcd_b)
  expected = x < 160 ? [1, 3, 8, 17] : [0, 0, 0, 0]
  raise "rgb #{x}" unless pins == expected
  sync = (168...200).cover?(x) ? 0 : 1
  raise "sync #{x}" unless lcd.get_output(:lcd_hsync) == sync
  edge(lcd)
end
raise 'line reset' unless lcd.get_output(:lcd_de) == 1
puts '160 active clocks, sync low on 168 through 199'
