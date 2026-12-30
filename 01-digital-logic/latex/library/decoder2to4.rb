behavior do
  # Each output is active when enabled and address matches
  y0 <= en & (a == lit(0, width: 2))
  y1 <= en & (a == lit(1, width: 2))
  y2 <= en & (a == lit(2, width: 2))
  y3 <= en & (a == lit(3, width: 2))
end
