require_relative 'pins'

calc = MOS::ALU.new('alu')
vectors = [
  [:ADC, 0x7f, 0x01, 0, [0x80,1,0,0,1]],
  [:ADC, 0xff, 0x00, 1, [0x00,0,1,1,0]],
  [:ADC, 0x80, 0xaa, 0, [0x2a,0,0,1,1]],
  [:SBC, 0x00, 0x00, 0, [0xff,1,0,0,0]],
  [:SBC, 0x80, 0x01, 1, [0x7f,0,0,1,1]],
  [:CMP, 0x01, 0xff, 0, [0x02,0,0,0,0]],
  [:CMP, 0x20, 0x20, 0, [0x00,0,1,1,0]],
  [:BIT, 0x0f, 0xc0, 1, [0x0f,1,1,0,1]],
  [:AND, 0x55, 0xaa, 0, [0x00,0,1,0,0]],
  [:ORA, 0x55, 0xaa, 0, [0xff,1,0,0,0]],
  [:EOR, 0xaa, 0xf0, 0, [0x5a,0,0,0,0]],
  [:ASL, 0x81, 0, 1, [0x02,0,0,1,0]],
  [:LSR, 0x01, 0, 1, [0x00,0,1,1,0]],
  [:ROL, 0x80, 0, 1, [0x01,0,0,1,0]],
  [:ROR, 0x02, 0, 1, [0x81,1,0,0,0]],
  [:INC, 0xff, 0, 0, [0x00,0,1,0,0]],
  [:DEC, 0x00, 0, 0, [0xff,1,0,0,0]]
]
vectors.each do |name, a, b, cin, want|
  op = MOS::ALU.const_get("OP_#{name}")
  drive(calc, op: op, d_flag: 0, a: a, b: b, c_in: cin)
  got = sample(calc, :result, :n, :z, :c, :v)
  raise [name, want, got].inspect unless want == got
end
puts "#{vectors.length} result and flag tuples"
