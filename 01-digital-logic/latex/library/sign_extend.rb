behavior do
  bits = port_width(:a)
  extra = port_width(:y) - bits
  y <= (extra.positive? ? cat(a[bits - 1].replicate(extra), a) : a)
end
