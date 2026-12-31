require 'circt'
require_relative '../../03-mos-6502/labs/08_fast'

# An adder in which no carry has to walk past 32 places. For every
# place we ask two things: does it make a carry by itself, and does it
# pass one on that comes from the right?
class TreeAdder < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :a, width: 32
  input :b, width: 32
  output :sum, width: 32

  # After round r, makes and passes speak for 2, 4, 8, 16 and 32 places.
  6.times do |r|
    wire :"makes#{r}", width: 32
    wire :"passes#{r}", width: 32
  end

  behavior do
    makes0 <= a & b
    passes0 <= a ^ b
    5.times do |r|
      far = 1 << r
      m, p = send(:"makes#{r}"), send(:"passes#{r}")
      send(:"makes#{r + 1}") <= m | (p & (m << far))
      send(:"passes#{r + 1}") <= p & (p << far)
    end
    # A place gets a carry if everything to the right of it makes one.
    sum <= passes0 ^ (makes5 << 1)
  end
end

if $PROGRAM_NAME == __FILE__
  random = Random.new(11)
  with_simulator(TreeAdder) do |s|
    20_000.times do
      a, b = 2.times.map { random.rand(1 << 32) >> random.rand(32) }
      s.poke(:a, a)
      s.poke(:b, b)
      s.evaluate
      raise "#{a} + #{b}" if s.peek(:sum) != (a + b) & 0xffff_ffff
    end
  end
  puts '20000 sums right'
  puts "a carry that walks: #{2 * 32} gates, the tree: #{1 + 2 * 5 + 1}"
end
