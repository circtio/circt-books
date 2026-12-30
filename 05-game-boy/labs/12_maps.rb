require_relative '11_panel'

def line(screen, startup: false, signal: :lcd_data_gb)
  pixels = {}
  busy = 0
  scan(screen, startup ? 453 : 456) do |dot|
    busy += 1 if screen.get_output(:mode) == 3
    if screen.get_output(:lcd_clkena) == 1
      pixels[dot] = screen.get_output(signal)
    end
  end
  raise "width #{pixels.size}" unless pixels.size == 160
  puts "first #{pixels.keys.first}, last #{pixels.keys.last}, busy #{busy}"
  pixels.values
end

if $PROGRAM_NAME == __FILE__
  bg = panel
  register(bg, 0x47, 0xe4)
  register(bg, 0x43, 253)
  register(bg, 0x42, 255)
  preload(bg, 0x1bff, [0x80])
  preload(bg, 0x080e, [0xff, 0])
  preload(bg, 0x100e, [0, 0xff])
  register(bg, 0x40, 0x81)
  raise 'wrap' unless line(bg, startup: true) == [1] * 3 + [2] * 157

  win = panel
  register(win, 0x47, 0xe4)
  register(win, 0x4a, 0)
  register(win, 0x4b, 19)
  preload(win, 0x1c00, [1])
  preload(win, 16, [0xff, 0, 0, 0xff])
  register(win, 0x40, 0xf1)
  expect = ->(shade) { [0] * 12 + [shade] * 8 + [0] * 140 }
  raise 'row 0' unless line(win, startup: true) == expect.call(1)
  register(win, 0x40, 0xd1)
  raise 'hidden' unless line(win) == expect.call(0)
  register(win, 0x40, 0xf1)
  raise 'row 1' unless line(win) == expect.call(2)
end
