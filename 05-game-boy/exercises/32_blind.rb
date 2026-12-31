# The mistake that somebody else's test found: behind CB, the code D3 is
# taken for one that doesn't exist. Our random test, with the second
# byte taken from the list of the first ones, and then any byte.
require_relative '../../04-apple-ii/labs/03_change'
require_relative '../labs/15_plans'
require_relative '../labs/12_cpu'
real = SM83
Object.send(:remove_const, :SM83)
SM83 = change('../../05-game-boy/labs/12_cpu.rb', 'SM83', 'SM83WithMistake',
              {'(data_in == 0xd3) & (extra != number(:extra, :prefix))' => 'data_in == 0xd3'})
require_relative '../labs/16_random'

def random_program(random)
  bytes = []
  while bytes.length < 65_536
    if random.rand(5) == 0
      bytes.push(0xcb, $blind ? CODES[random.rand(CODES.length)] : random.rand(256))
    else
      bytes << CODES[random.rand(CODES.length)]
    end
  end
  bytes.first(65_536)
end

[true, false].each do |blind|
  $blind = blind
  tried = 0
  with_simulator(SM83) do |s|
    300.times { |seed| tried += side_by_side(s, seed, 200).values.sum }
    puts "#{blind ? 'from the list' : 'any byte'}: nothing found in #{tried} instructions"
  rescue RuntimeError => e
    puts "#{blind ? 'from the list' : 'any byte'}: found after #{tried} instructions, #{e.message}"
  end
end
