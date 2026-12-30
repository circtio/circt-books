require_relative '../labs/06_slow'

def run_with(name, changes)
  type = change('06_slow.rb', 'Slow', name, changes)
  with_simulator(type) do |s|
    yield s if block_given?
    s.poke(:rst, 1).step(:clk)
    s.poke(:rst, 0).evaluate
    ticks = 0
    until s.peek(:pc) >= 0x0209 && s.peek(:pc) < 0x0300 || ticks > 400
      s.step(:clk).evaluate
      ticks += 1
    end
    "A is #{s.peek(:a)} after #{ticks} ticks"
  end
end

[14, 7, 3, 2, 1].each do |ticks|
  result = run_with("Every#{ticks}", {'tick == 13' => "tick == #{ticks - 1}"})
  puts "#{ticks} ticks to a cycle: #{result}"
end

fast = {'tick == 13' => 'tick == mux(fast, lit(1, width: 4), lit(13, width: 4))',
        "  input :rst\n" => "  input :rst\n  input :fast\n"}
puts "fast at 0: #{run_with('Switch0', fast) { |s| s.poke(:fast, 0) }}"
puts "fast at 1: #{run_with('Switch1', fast) { |s| s.poke(:fast, 1) }}"
