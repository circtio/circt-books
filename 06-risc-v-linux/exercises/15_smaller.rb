require_relative '../labs/09_change'
require_relative '../labs/10_table'
require_relative '../labs/10_c'
require_relative '../labs/15_core'

def with(name, changes)
  change('15_fetch.rb', 'Fetch', "Fetch#{name}", changes)
  change('15_core.rb', 'Core', "Core#{name}", {':fetch, Fetch,' => ":fetch, Fetch#{name},"})
end

# One bit: it does what it did the last time. 3 stands for yes, 0 for no.
types = {'as it is' => Core}
types['one bit'] = with('One', {
  'mux(sure == 3, sure, (sure + 1)[1..0])' => 'lit(3, width: 2)',
  'mux(sure == 0, sure, (sure - 1)[1..0])' => 'lit(0, width: 2)',
  'lit(2, width: 2))' => 'lit(3, width: 2))'
})
# Fewer places: the upper bits of the slot are always 0. The name in the
# table has to get longer, so we compare two more bits in front.
{16 => 4, 4 => 2, 1 => 0}.each do |places, bits|
  slot = ->(pc) { bits.zero? ? 'lit(0, width: 6)' : "cat(lit(0, width: #{6 - bits}), #{pc}[#{bits + 1}..2])" }
  # The name has only 24 bits, so its uppermost six make room.
  short = ->(pc) { "cat(#{pc}[25..8], #{pc}[7..2])" }
  types["#{places} places"] = with("P#{places}", {
    'slot <= pc[7..2]' => "slot <= #{slot.('pc')}",
    'learn_slot <= learn_pc[7..2]' => "learn_slot <= #{slot.('learn_pc')}",
    'entry[57..34] == pc[31..8]' => "entry[57..34] == #{short.('pc')}",
    'name = learn_pc[31..8]' => "name = #{short.('learn_pc')}"
  })
end
types.each do |how, type|
  ticks = %w[primes sort].map do |name|
    bench = Bench.new(type, program(name), start: 0x8000_0000).run
    format('%s %.3f', name, bench.ticks_each)
  end
  puts "#{how.ljust(10)} #{ticks.join('   ')}"
end
