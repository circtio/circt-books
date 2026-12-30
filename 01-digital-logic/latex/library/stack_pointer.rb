# Sequential block for stack pointer
# Push decrements, pop increments (6502-style stack)
sequential clock: :clk, reset: :rst, reset_values: { q: :initial_rhdl } do
  # Priority: push > pop
  sp_dec = q - lit(1, width: q.width)
  sp_inc = q + lit(1, width: q.width)
  q <= mux(push, sp_dec, mux(pop, sp_inc, q))
end

# Combinational outputs for empty/full flags
behavior do
  empty <= (q == lit(param(:initial_rhdl), width: q.width))
  full <= (q == lit(0, width: q.width))
end
