require_relative '03_asm'

# Multiply and divide. They have the shape of an addition.
%w[mul mulh mulhsu mulhu div divu rem remu].each_with_index do |name, f3|
  CHART[name] = [:r, 0x33, f3, 0x01]
end

# Ruby rounds down, but a processor rounds towards zero.
def quotient(a, b) = (a.abs / b.abs) * (a.negative? == b.negative? ? 1 : -1)

PRODUCTS = {
  'mul' => ->(a, b) { a * b },
  'mulh' => ->(a, b) { (signed(a) * signed(b)) >> 32 },
  'mulhsu' => ->(a, b) { (signed(a) * b) >> 32 },
  'mulhu' => ->(a, b) { (a * b) >> 32 },
  'div' => ->(a, b) { b == 0 ? -1 : quotient(signed(a), signed(b)) },
  'divu' => ->(a, b) { b == 0 ? -1 : a / b },
  'rem' => ->(a, b) { b == 0 ? a : signed(a) - signed(b) * quotient(signed(a), signed(b)) },
  'remu' => ->(a, b) { b == 0 ? a : a % b }
}
