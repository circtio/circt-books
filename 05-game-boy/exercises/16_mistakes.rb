require_relative '../labs/15_plans'

# Plant a mistake in the plans, one for each run, and see how long the
# random test needs to find it.
MISTAKES = {
  'none' => ->(p) {},
  'DEC E sets C too' => ->(p) { p[0x1d] = [p[0x1d][0].merge(flags: ZNHC)] },
  'RET Z takes a cycle less' => ->(p) { p[0xc8] = [{test: 1}, *p[0xc8].drop(1).first(2), finish(whole: :pc)] },
  'LDH (n),A writes to HL' => ->(p) { p[0xe0] = [p[0xe0][0], p[0xe0][1].merge(where: :hl), finish] },
  'SET 7,(HL) forgets to write' => ->(p) { p[256 + 0xfe] = [get(:hl), {}, finish] }
}
name = MISTAKES.keys[(ARGV[0] || 1).to_i]
MISTAKES[name].(PLANS)
require_relative '../labs/16_random'

tried = 0
with_simulator(SM83) do |s|
  400.times do |seed|
    tried += side_by_side(s, seed, 200).values.sum
  end
  puts "#{name}: not found in #{tried} instructions"
rescue RuntimeError => e
  puts "#{name}: found after #{tried} instructions, #{e.message}"
end
