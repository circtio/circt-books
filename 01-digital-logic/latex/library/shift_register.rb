sequential clock: :clk, reset: :rst, reset_values: { q: 0 } do
  # Shift right: d_in becomes MSB, shift others down
  shift_right = cat(d_in, q[7..1])
  # Shift left: d_in becomes LSB, shift others up
  shift_left = cat(q[6..0], d_in)
  # Select direction
  shift_result = mux(dir, shift_left, shift_right)
  # Priority: load > shift
  q <= mux(load, d, mux(en, shift_result, q))
end

# Combinational output for serial data
behavior do
  # Serial out: LSB when right, MSB when left
  d_out <= mux(dir, q[7], q[0])
