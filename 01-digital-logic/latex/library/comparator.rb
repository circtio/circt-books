bits = port_width(:a)
# Unsigned comparisons
unsigned_eq = local(:unsigned_eq, a == b, width: 1)
unsigned_gt = local(:unsigned_gt, a > b, width: 1)
unsigned_lt = local(:unsigned_lt, a < b, width: 1)

# Sign bits
a_sign = local(:a_sign, a[bits - 1], width: 1)
b_sign = local(:b_sign, b[bits - 1], width: 1)

# Signed comparisons:
# If signs differ: negative < positive
# If signs same: compare as unsigned
signs_differ = local(:signs_differ, a_sign ^ b_sign, width: 1)

# When signs differ: a<b if a is negative (a_sign=1)
# When signs same: use unsigned comparison
signed_lt = local(:signed_lt, mux(signs_differ, a_sign, unsigned_lt), width: 1)
signed_gt = local(:signed_gt, mux(signs_differ, b_sign, unsigned_gt), width: 1)
