require_relative '../../labs/02/20_predict'
require_relative '../../labs/02/21_count'

# The cost of a letter when the squares are added up in a byte.
def cost_in_bytes(cx, cy)
  cost = x = y = 0
  LIMIT.times do
    cost += 14 + (x < 0 ? 77 : 65)
    return cost + 41 if x.abs > 15

    cost += y < 0 ? 77 : 65
    return cost + 41 if y.abs > 15

    cost += 98
    return cost + 41 if ((x * x + y * y) & 255) > 64

    cost += as_byte(x * x - y * y) < 0 ? 130 : 102
    cost += ((x < 0) != (y < 0) ? 137 : 121) + 36
    x, y = hop_in_bytes(x, y, cx, cy)
  end
  cost + 50
end

late = YS.sum do |cy|
  XS.sum { |cx| cost_in_bytes(cx, cy) - letter_cost(cx, cy, 15) }
end
puts "letter 97: #{cost_in_bytes(-5, -4) - letter_cost(-5, -4, 15)} cycles late"
puts "all of them: #{late} cycles", 'ok'
raise 'not everything' unless late == 6_957_148 - 6_911_002
