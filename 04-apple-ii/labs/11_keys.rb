require_relative '11_keyboard'
require_relative '10_wire'

if $PROGRAM_NAME == __FILE__
  with_simulator(Keyboard) do |s|
    s.poke(:key_clk, 1).poke(:key_data, 1).poke(:taken, 0)
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate

    # Send some codes, and take the letter if there's one waiting
    say = lambda do |codes, take: true|
      codes.each { |code| send_keys(s, frame(code)) }
      key = s.peek(:key)
      s.poke(:taken, 1).step(:clk).poke(:taken, 0).evaluate if take
      key > 127 ? (key - 128).chr : 'nothing'
    end

    puts "press A:          #{say.([0x1c])}"
    puts "let it go:        #{say.([0xf0, 0x1c])}"
    puts "press shift:      #{say.([0x12])}"
    puts "press 1:          #{say.([0x16])}"
    puts "let 1 go:         #{say.([0xf0, 0x16])}"
    puts "let shift go:     #{say.([0xf0, 0x12])}"
    puts "press 1 again:    #{say.([0x16])}"
    puts "press F1:         #{say.([0x05])}"
    say.([0x1b], take: false)
    puts "S, and D at once: #{say.([0x23])}"
  end
end
