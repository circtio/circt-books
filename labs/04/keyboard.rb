require_relative 'serial'

def type_scan(kbd, code)
  events = edges(frame(code))
  1.upto(165) do |i|
    send_pins(kbd, events, i)
    pulse(kbd)
  end
  kbd.get_output(:k)
end

def acknowledge(kbd)
  kbd.set_input(:read, 1)
  pulse(kbd)
  kbd.set_input(:read, 0)
  kbd.get_output(:k)
end

kbd = Apple::Keyboard.new('keys')
drive(kbd, clk_14m: 0, reset: 1, ps2_clk: 1, ps2_data: 1, read: 0)
pulse(kbd)
kbd.set_input(:reset, 0)
a = type_scan(kbd, 0x1c)
b = type_scan(kbd, 0x32)
after = acknowledge(kbd)
raise 'single buffer' unless [a, b, after] == [0xc1, 0xc2, 0x42]
type_scan(kbd, 0x12)
shifted = type_scan(kbd, 0x1e)
type_scan(kbd, 0xf0)
released = type_scan(kbd, 0x12)
raise 'live Shift' unless [shifted, released] == [0xc0, 0xb2]
acknowledge(kbd)
type_scan(kbd, 0x14)
ctrl_a = type_scan(kbd, 0x1c)
raise 'Ctrl' unless ctrl_a == 0x81
puts [a, b, after, shifted, released, ctrl_a].map { |v| '%02X' % v }.join(' ')
