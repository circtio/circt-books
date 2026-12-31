require_relative '../labs/09_change'
require_relative '../labs/10_table'
require_relative '../labs/10_c'
require_relative '../labs/16_core'

# rest is what hasn't been used of low. When it's 0 there's nothing left
# to add, and the result has to go right by the places that are missing.
change('16_muldiv.rb', 'MulDiv', 'QuickMulDiv', {
  'STATE = {busy: 1,' => 'STATE = {unused: 32, busy: 1,',
  "    ok <= busy & (count == 32)\n" => "    over = (count == 32) | (~which[2] & (unused == 0))\n    ok <= busy & over\n",
  "whole = cat(high[31..0], low)" => "whole = local(:whole, cat(high[31..0], low) >> mux(which[2], lit(0, width: 6), (lit(32, width: 6) - count)[5..0]), width: 64)",
  "runs = busy & (count != 32)" =>
    "runs = busy & (count != 32) & (dividing | (unused != 0))\n" \
    "    unused <= mux(starts, mux(minus_a, (~a + 1)[31..0], a), mux(runs, cat(lit(0, width: 1), unused[31..1]), unused))"
})
change('16_core.rb', 'Core', 'QuickCore', {':muldiv, MulDiv,' => ':muldiv, QuickMulDiv,'})

random = Random.new(16)
table = Class.new do
  def initialize(type)
    @s = SIMULATORS::Simulator.new(SIMULATORS.sim_json(type.to_circt_design, backend: :jit), backend: :jit)
    tick(rst: 1, want: 0)
  end

  def tick(pins)
    @s.poke('clk', 0)
    pins.each { |name, value| @s.poke(name.to_s, value) }
    @s.evaluate
    @s.poke('clk', 1)
    @s.tick
  end

  def ask(which, a, b)
    ticks = 0
    loop do
      tick(rst: 0, want: 1, which: which, a: a, b: b)
      ticks += 1
      break if @s.peek('ok') == 1
    end
    result = @s.peek('result')
    tick(want: 0)
    tick(want: 0)
    [result, ticks]
  end
end
old = table.new(MulDiv)
new = table.new(QuickMulDiv)
2000.times do
  which = random.rand(8)
  a, b = 2.times.map { random.rand(1 << 32) >> random.rand(32) }
  a = 0xffff_ffff - a if random.rand(4) == 0
  raise "#{which} #{a} #{b}" if old.ask(which, a, b)[0] != new.ask(which, a, b)[0]
end
puts '2000 results are the same'
{Core => 'always 32', QuickCore => 'stops early'}.each do |type, how|
  bench = Bench.new(type, program('matrix', march: 'rv32im'), start: 0x8000_0000).run
  puts "#{how.ljust(12)} #{bench.ticks} ticks"
end
