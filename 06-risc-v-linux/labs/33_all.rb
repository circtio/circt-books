require_relative '../../03-mos-6502/labs/08_fast'
require_relative '33_long'
require_relative '33_expand'

# There are only 65,536 short instructions, so we can try them all.
with_simulator(Expand) do |s|
  good = 0
  65_536.times do |half|
    next if half % 4 == 3          # that's the beginning of a long one

    s.poke(:short, half)
    s.evaluate
    raise format('%04x', half) if s.peek(:long) != long(half)

    good += 1 if long(half) != 0
  end
  puts "all are right, #{good} of them are instructions"
end
