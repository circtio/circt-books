require 'circt'
require_relative '../../03-mos-6502/labs/08_fast'

# A shift by 0 to 31 places, out of five shifts that either happen or don't
class Shifter < CIRCT::Component
  include CIRCT::DSL::Behavior
  input :a, width: 32
  input :places, width: 5
  output :left, width: 32
  output :right, width: 32

  behavior do
    l = r = a
    [4, 3, 2, 1, 0].each do |i|
      far = 1 << i
      l = local(:"left#{i}", mux(places[i], cat(l[31 - far..0], lit(0, width: far)), l), width: 32)
      r = local(:"right#{i}", mux(places[i], cat(lit(0, width: far), r[31..far]), r), width: 32)
    end
    left <= l
    right <= r
  end
end

random = Random.new(5)
with_simulator(Shifter) do |s|
  5000.times do
    a, places = random.rand(1 << 32), random.rand(32)
    s.poke(:a, a)
    s.poke(:places, places)
    s.evaluate
    wanted = [(a << places) & 0xffff_ffff, a >> places]
    raise "#{a} #{places}" if [s.peek(:left), s.peek(:right)] != wanted
  end
end
puts '5000 shifts, both ways, are right'
