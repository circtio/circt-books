require_relative '../labs/11_alu'
require_relative '../../04-apple-ii/labs/03_change'
require_relative '../../03-mos-6502/labs/08_fast'

# What goes wrong if DAA doesn't look at H?
blind = change('../../05-game-boy/labs/11_alu.rb', 'Alu', 'Blind', {
  'h_in | (~n_in & (left[3..0] > 9))' => '~n_in & (left[3..0] > 9)'
})
in_tens = ->(n) { n / 10 * 16 + n % 10 }
wrong = []
with_simulator(blind) do |s|
  100.times do |a|
    100.times do |b|
      s.poke(:op, ADD).poke(:left, in_tens.(a)).poke(:right, in_tens.(b)).evaluate
      sum, h, c = s.peek(:result), s.peek(:h), s.peek(:c)
      s.poke(:op, DAA).poke(:left, sum).poke(:n_in, 0).poke(:h_in, h).poke(:c_in, c).evaluate
      wrong << [a, b, s.peek(:result)] if s.peek(:result) != in_tens.((a + b) % 100)
    end
  end
end
puts "#{wrong.length} of 10000 sums are wrong"
a, b, got = wrong.first
puts "the first: #{a} + #{b} = #{got.to_s(16)}"
