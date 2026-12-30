require_relative '../labs/07_tens'

class TensBoth < CIRCT::Component
  input :a, width: 8
  input :m, width: 8
  input :c
  input :subtract
  output :sum, width: 8
  output :carry

  behavior do
    # Taking away 7 is the same as adding 9 - 7, and one more.
    nines_low = 9 - m[3..0]
    nines_high = 9 - m[7..4]
    low = local(:low, mux(subtract, nines_low[3..0], m[3..0]), width: 4)
    high = local(:high, mux(subtract, nines_high[3..0], m[7..4]), width: 4)
    units = local(:units, cat(lit(0, width: 1), a[3..0]) +
                          cat(lit(0, width: 1), low) + c, width: 5)
    over = local(:over, units > 9, width: 1)
    tens = local(:tens, cat(lit(0, width: 1), a[7..4]) +
                        cat(lit(0, width: 1), high) + over, width: 5)
    above = local(:above, tens > 9, width: 1)
    right = local(:right, mux(over, units + 6, units), width: 4)
    left = local(:left, mux(above, tens + 6, tens), width: 4)
    sum <= cat(left, right)
    carry <= above
  end
end

both = TensBoth.new
numbers = (0..99).to_a
[0, 1].product([0, 1], numbers, numbers) do |c, subtract, a, m|
  drive(both, a: in_tens(a), m: in_tens(m), c: c, subtract: subtract)
  total = subtract == 1 ? a - m - (1 - c) : a + m + c
  carry = subtract == 1 ? (total < 0 ? 0 : 1) : total / 100
  check(both, sum: in_tens(total % 100), carry: carry)
end
puts '40000 sums are right'
