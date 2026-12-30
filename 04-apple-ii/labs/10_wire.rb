require_relative '10_receiver'
require_relative '../../03-mos-6502/labs/08_fast'

# What goes over the wire for one byte
def frame(code)
  data = 8.times.map { |i| code[i] }
  [0, *data, data.sum.even? ? 1 : 0, 1]
end

# Play the keyboard. A bit lasts for 2 * half ticks.
def send_keys(s, bits, half: 600)
  wait = lambda do |ticks|
    ticks.times do
      s.step(:clk).evaluate
      yield if block_given?
    end
  end
  bits.each do |bit|
    s.poke(:key_data, bit)
    wait.(half / 2)
    s.poke(:key_clk, 0)
    wait.(half)
    s.poke(:key_clk, 1)
    wait.(half / 2)
  end
  wait.(20)
end

# The bytes that the receiver finds in some bits
def received(s, bits, half: 600)
  codes = []
  send_keys(s, bits, half: half) do
    codes << s.peek(:code) if s.peek(:fresh) == 1
  end
  codes
end

if $PROGRAM_NAME == __FILE__
  with_simulator(Receiver) do |s|
    s.poke(:key_clk, 1).poke(:key_data, 1).poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    show = ->(codes) { codes.map { |code| format('%02X', code) }.inspect }

    puts "1C goes over as #{frame(0x1c).join}"
    puts "all is well:         #{show.(received(s, frame(0x1c)))}"
    wrong = frame(0x1c)
    wrong[4] ^= 1
    puts "one bit is wrong:    #{show.(received(s, wrong))}"
    puts "and the next is:     #{show.(received(s, frame(0x32)))}"

    puts "only 7 bits come:    #{show.(received(s, frame(0x21).first(7)))}"
    puts "straight after that: #{show.(received(s, frame(0x23)))}"
    send_keys(s, [])
    4_200.times { s.step(:clk) }
    puts "after a pause:       #{show.(received(s, frame(0x24)))}"

    256.times do |code|
      back = received(s, frame(code), half: 8)
      raise "#{code} went wrong" unless back == [code]
    end
    puts 'all 256 bytes come through'
  end
end
