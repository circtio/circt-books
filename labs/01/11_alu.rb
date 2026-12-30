require_relative '04_pins'

alu = H::ALU.new(width: 8)
def trial(unit, op, a, b, cin, r, c, v)
  drive(unit, op: op, a: a, b: b, cin: cin)
  check(unit, result: r, cout: c, overflow: v, zero: r.zero? ? 1 : 0,
        negative: r[7])
end

results = [0x83, 0x7f, 0x00, 0x83, 0x83, 0x7e, 0x04, 0x20,
           0xe0, 0x06, 0x60, 0x02, 0x40, 0x01, 0x82, 0x80]
results.each_with_index do |r, op|
  c = (6..11).cover?(op) ? 1 : 0
  v = op == 1 ? 1 : 0
  trial(alu, op, 0x81, 2, 0, r, c, v)
  printf "%X -> %02X C%d V%d\n", op, r, c, v
end
trial(alu, H::ALU::OP_ADD, 0xff, 0, 1, 0, 1, 0)
trial(alu, H::ALU::OP_SUB, 0, 0, 1, 0xff, 1, 0)
trial(alu, H::ALU::OP_SHR, 0x81, 8, 0, 0x81, 1, 0)
trial(alu, H::ALU::OP_INC, 0x7f, 0, 0, 0x80, 0, 1)
trial(alu, H::ALU::OP_DEC, 0x80, 0, 0, 0x7f, 0, 1)
[H::ALU::OP_DIV, H::ALU::OP_MOD].each do |op|
  trial(alu, op, 0xff, 0, 0, 0, 1, 0)
end
trial(alu, H::ALU::OP_OR,  0x0c, 0x0a, 0, 0x0e, 0, 0)
trial(alu, H::ALU::OP_XOR, 0x0c, 0x0a, 0, 0x06, 0, 0)
puts '16 operations, 7 boundary cases, 2 overlap cases'
