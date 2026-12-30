require_relative 'pins'

def frame(scan)
  bits = Array.new(8) { |i| scan[i] }
  [0, *bits, bits.sum.even? ? 1 : 0, 1]
end

def edges(bits, first = 1)
  events = {}
  bits.each_with_index do |bit, i|
    [1, 0, 1].each_with_index do |level, j|
      events[first + (3 * i + j) * 5] = [level, bit]
    end
  end
  events
end

def scans(*codes)
  codes.each_with_index.each_with_object({}) do |(code, i), all|
    all.merge!(edges(frame(code), 215 + i * 865))
  end
end

def send_pins(part, events, tick)
  level, bit = events[tick]
  return unless level
  part.set_input(:ps2_clk, level)
  part.set_input(:ps2_data, bit)
end

if __FILE__ == $PROGRAM_NAME
  r = Apple::PS2Controller.new('receiver')
  drive(r, clk: 0, reset: 1, ps2_clk: 1, ps2_data: 1)
  pulse(r, :clk)
  r.set_input(:reset, 0)
  bits = frame(0x32)
  bits[9] ^= 1
  events = edges(frame(0x1c) + bits)
  changes = []
  last = 0
  1.upto(333) do |tick|
    send_pins(r, events, tick)
    pulse(r, :clk)
    dav, code = outs(r, :scan_dav, :scan_code)
    changes << [tick, dav, code] if dav != last
    last = dav
  end
  p changes
  raise 'decoder' unless changes == [[157, 1, 28], [172, 0, 28], [322, 1, 50]]
end
