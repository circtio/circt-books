behavior do
  bits = port_width(:a)
  result = local(:result, a + b + cin, width: bits + 1)
  sum <= result[(bits - 1)..0]
  cout <= result[bits]

