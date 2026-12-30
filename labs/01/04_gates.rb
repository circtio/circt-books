require_relative '04_pins'

class NandNetwork < CIRCT::Component
  input :a
  input :b
  output :different
  output :either
  output :both

  behavior do
    n = local(:n_ab, ~(a & b), width: 1)
    left = ~(a & n)
    right = ~(b & n)
    different <= ~(left & right)
    either <= ~(~a & ~b)
    both <= ~(n & n)
  end
end

if $PROGRAM_NAME == __FILE__
  net = NandNetwork.new
  xnor = H::XnorGate.new
  rows = [
    # a  b  AND OR XOR XNOR
    [0, 0, 0, 0, 0, 1],
    [0, 1, 0, 1, 1, 0],
    [1, 0, 0, 1, 1, 0],
    [1, 1, 1, 1, 0, 1]
  ]
  rows.each do |a, b, both, either, different, same|
    drive(net, a: a, b: b)
    check(net, both: both, either: either, different: different)
    drive(xnor, a0: a, a1: b)
    check(xnor, y: same)
    puts "#{a} #{b} -> #{both} #{either} #{different} #{same}"
  end
end
