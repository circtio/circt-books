sequential clock: :clk, reset: :rst, reset_values: { q: 0 } do
  # Count up or down
  count_up = q + lit(1, width: 8)
  count_down = q - lit(1, width: 8)
  count_result = mux(up, count_up, count_down)
  # load > count
  q <= mux(load, d, mux(en, count_result, q))
end

# Combinational outputs
behavior do
  # Terminal count: max (0xFF) when up, 0 when down
  is_max = (q == lit(0xFF, width: 8))
  is_zero = (q == lit(0, width: 8))
  tc <= mux(up, is_max, is_zero)
  zero <= is_zero
