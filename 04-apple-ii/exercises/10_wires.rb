require_relative '../labs/10_wire'
require_relative '../labs/03_change'

def with(type)
  with_simulator(type) do |s|
    s.poke(:key_clk, 1).poke(:key_data, 1)
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    yield s
  end
end

# The data comes some ticks after the clock has fallen.
with(Receiver) do |s|
  bits = frame(0x55)
  first_bad = (0..5).find do |late|
    codes = []
    before = 1
    ([1] + bits + [1]).each_cons(2) do |old, new|
      1200.times do |tick|
        s.poke(:key_clk, tick < 600 ? 0 : 1)
        s.poke(:key_data, tick < late ? old : new)
        s.step(:clk).evaluate
        codes << s.peek(:code) if s.peek(:fresh) == 1
      end
    end
    5000.times { s.step(:clk) }
    codes != [0x55]
  end
  puts "wrong when the data is #{first_bad} ticks late"
end

# Eight ticks at the same level, before we believe it
change('10_receiver.rb', 'Receiver', 'Careful', {
  "  wire :clk_3\n" => "  wire :clk_3\n  wire :seen, width: 8\n",
  "clk_3: 1, data_1" => "clk_3: 1, seen: 255, data_1",
  "    clk_3 <= clk_2\n" => <<~'END',
    seen <= cat(seen[6..0], clk_2)
    level = mux(seen == 255, lit(1, width: 1), mux(seen == 0, lit(0, width: 1), clk_3))
    clk_3 <= level
  END
  'falls = clk_3 & ~clk_2' => 'falls = clk_3 & ~level'
})
{'Receiver' => Receiver, 'Careful' => Careful}.each do |name, type|
  with(type) do |s|
    spike = lambda do
      s.poke(:key_clk, 0)
      2.times { s.step(:clk) }
      s.poke(:key_clk, 1)
      100.times { s.step(:clk) }
    end
    spike.()
    puts "#{name}: after a spike #{received(s, frame(0x1c)).inspect}"
  end
end
