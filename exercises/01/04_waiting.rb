require_relative '../../labs/01/04_pins'

class Waiting < CIRCT::Component
  input :valid
  input :ready
  output :starved
  output :blocked
  output :waiting

  behavior do
    starved <= ready & ~valid
    blocked <= valid & ~ready
    waiting <= valid ^ ready
  end
end

unit = Waiting.new
[[0, 0, 0, 0], [0, 1, 1, 0], [1, 0, 0, 1], [1, 1, 0, 0]].each do |v, r, s, b|
  drive(unit, valid: v, ready: r)
  check(unit, starved: s, blocked: b, waiting: s + b)
end
puts 'ok'
