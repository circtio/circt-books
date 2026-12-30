input :d
input :clk
input :rst
input :en
output :q
output :qn

# Sequential block for the flip-flop register
# Priority: rst > ~en (hold) > d
sequential clock: :clk, reset: :rst, reset_values: { q: 0 } do
  q <= mux(en, d, q)
end

# Combinational block for inverted output
behavior do
  qn <= ~q
end
