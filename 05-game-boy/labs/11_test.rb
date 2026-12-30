require_relative '11_alu'
require_relative '../../03-mos-6502/labs/08_fast'

# Compare the sums with Ruby's, for every pair of numbers.
def sum_in_ruby(op, a, b, c)
  whole, low = case op
               when ADC then [a + b + c, a % 16 + b % 16 + c]
               when SBC then [a - b - c, a % 16 - b % 16 - c]
               end
  minus = op == SBC ? 1 : 0
  [whole % 256, whole % 256 == 0 ? 1 : 0, minus,
   (0..15).cover?(low) ? 0 : 1, (0..255).cover?(whole) ? 0 : 1]
end

OUTS = %i[result z n h c]
with_simulator(Alu) do |s|
  look = -> { OUTS.map { |name| s.peek(name) } }
  tried = 0
  [ADC, SBC].each do |op|
    s.poke(:op, op)
    [0, 1].each do |c|
      s.poke(:c_in, c)
      256.times do |a|
        s.poke(:left, a)
        # a third of the pairs, another third for each a
        (a % 3).step(255, 3) do |b|
          s.poke(:right, b).evaluate
          raise "#{op}: #{a} #{b} #{c}" unless look.() == sum_in_ruby(op, a, b, c)

          tried += 1
        end
      end
    end
  end
  puts "#{tried} sums are right"

  # Counting in tens: add or subtract two numbers of two digits, and
  # then let DAA put it right.
  in_tens = ->(n) { n / 10 * 16 + n % 10 }
  100.times do |a|
    100.times do |b|
      {ADD => a + b, SUB => a - b}.each do |op, should|
        s.poke(:op, op).poke(:left, in_tens.(a)).poke(:right, in_tens.(b)).evaluate
        sum, _, n, h, c = look.()
        s.poke(:op, DAA).poke(:left, sum)
        s.poke(:n_in, n).poke(:h_in, h).poke(:c_in, c).evaluate
        digits, _, _, _, carry = look.()
        right = digits == in_tens.(should % 100) &&
                carry == ((0..99).cover?(should) ? 0 : 1)
        raise "#{a} #{op} #{b}" unless right
      end
    end
  end
  puts '20000 sums in tens are right'
end
