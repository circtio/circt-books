require 'circt'

# Multiplies and divides, one bit in each tick
class MulDiv < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :want
  input :which, width: 3         # mul mulh mulhsu mulhu div divu rem remu
  input :a, width: 32
  input :b, width: 32
  output :result, width: 32
  output :ok

  STATE = {busy: 1, count: 6, high: 33, low: 32, other: 32, minus: 1, minus_rest: 1}
  STATE.each { |name, width| wire name, width: width }

  behavior do
    ok <= busy & (count == 32)
    # Both numbers were made positive. Now the result gets its sign.
    whole = cat(high[31..0], low)
    product = local(:product, mux(minus, (~whole + 1)[63..0], whole), width: 64)
    quotient = mux(minus, (~low + 1)[31..0], low)
    rest = mux(minus_rest, (~high[31..0] + 1)[31..0], high[31..0])
    result <= case_select(which, {
      0 => product[31..0], 4 => quotient, 5 => quotient, 6 => rest, 7 => rest
    }, default: product[63..32])
  end

  sequential clock: :clk, reset: :rst, reset_values: STATE.transform_values { 0 } do
    dividing = which[2]
    has_sign_a = mux(dividing, ~which[0], which[1..0] != 3)
    has_sign_b = mux(dividing, ~which[0], ~which[1])
    minus_a = has_sign_a & a[31]
    minus_b = has_sign_b & b[31]
    starts = want & ~busy
    runs = busy & (count != 32)
    zero = lit(0, width: 1)

    # Multiply: add if the lowest bit is 1, then everything moves right.
    sum = high + mux(low[0], cat(zero, other), lit(0, width: 33))
    # Divide: everything moves left, then subtract if there's enough.
    moved = cat(high[31..0], low[31])
    enough = moved >= cat(zero, other)
    left_over = mux(enough, moved - cat(zero, other), moved)

    busy <= starts | runs
    count <= mux(runs, count + 1, lit(0, width: 6))
    high <= mux(starts, lit(0, width: 33),
            mux(runs, mux(dividing, left_over, cat(zero, sum[32..1])), high))
    low <= mux(starts, mux(minus_a, ~a + 1, a),
           mux(runs, mux(dividing, cat(low[30..0], enough), cat(sum[0], low[31..1])), low))
    other <= mux(starts, mux(minus_b, ~b + 1, b), other)
    # Dividing by 0 has to give all ones, and never minus that.
    minus <= mux(starts, (minus_a ^ minus_b) & ~(dividing & (b == 0)), minus)
    minus_rest <= mux(starts, minus_a, minus_rest)
  end
end
