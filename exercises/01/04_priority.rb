require_relative '../../labs/01/04_pins'

class Priority < CIRCT::Component
  input :valid1
  input :valid2
  input :ready
  output :take1
  output :take2

  behavior do
    take1 <= valid1 & ready
    take2 <= valid2 & ready & ~valid1
  end
end

unit = Priority.new
[
  # v1 v2 r  t1 t2
  [0, 0, 0, 0, 0],
  [0, 0, 1, 0, 0],
  [0, 1, 0, 0, 0],
  [0, 1, 1, 0, 1],
  [1, 0, 0, 0, 0],
  [1, 0, 1, 1, 0],
  [1, 1, 0, 0, 0],
  [1, 1, 1, 1, 0]
].each do |v1, v2, r, t1, t2|
  drive(unit, valid1: v1, valid2: v2, ready: r)
  check(unit, take1: t1, take2: t2)
end
puts 'ok'
