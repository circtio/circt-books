require_relative 'pins'

part = MOS::ALU.new('decimal')
cases = [
  [Dec::OP_ADC, 0x09, 0x01, 0, 0x10, 0, 0],
  [Dec::OP_ADC, 0x49, 0x50, 1, 0x00, 1, 0],
  [Dec::OP_ADC, 0x70, 0x10, 0, 0x80, 0, 1],
  [Dec::OP_SBC, 0x10, 0x01, 1, 0x09, 1, 0],
  [Dec::OP_SBC, 0x00, 0x01, 1, 0x99, 0, 0],
  [Dec::OP_SBC, 0x80, 0x01, 1, 0x79, 1, 1]
]
cases.each do |op, a, b, cin, byte, carry, ov|
  drive(part, op: op, a: a, b: b, d_flag: 1, c_in: cin)
  got = sample(part, :result, :n, :z, :c, :v)
  want = [byte, byte >> 7, byte.zero? ? 1 : 0, carry, ov]
  raise [a, b, want, got].inspect unless got == want
  puts format('%02X %d %d %d %d', *got)
end
