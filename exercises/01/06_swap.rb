require_relative '../../labs/01/04_pins'

class Swap < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :swap
  output :first, width: 8
  output :second, width: 8

  behavior do
    first <= mux(swap, b, a)
    second <= mux(swap, a, b)
  end
end

unit = Swap.new
drive(unit, a: 0xf8, b: 0x19, swap: 0)
check(unit, first: 0xf8, second: 0x19)
drive(unit, swap: 1)
check(unit, first: 0x19, second: 0xf8)
puts 'ok'
