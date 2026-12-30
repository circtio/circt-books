require_relative 'change'

change('12_cpu.rb', 'WithCarry', [
  ["  wire :z\n", "  wire :z\n  wire :c\n  wire :carry\n"],
  ["  port [:alu, :result] => :sum\n",
   "  port [:alu, :result] => :sum\n  port [:alu, :cout] => :carry\n"],
  ['0xf9 => 3, 0xfa => 3', '0xf9 => 3, 0xfa => 3, 0xf6 => 3'],
  ['{0xf8 => z,', '{0xf6 => c, 0xf8 => z,'],
  ['z: 0} do', 'z: 0, c: 0} do'],
  ["    z <= mux(write_z, result == 0, z)\n",
   "    z <= mux(write_z, result == 0, z)\n" \
   "    adding = (ir[7..4] == 3) | (ir[7..4] == 4)\n" \
   "    c <= mux(adding & (state == EXECUTE), carry, c)\n"]
])

# A in boxes 10, B in box 11: is there a carry, or a borrow?
[[0x3b, ->(a, b) { a + b > 255 }], [0x4b, ->(a, b) { a < b }]].each do |instruction, rule|
  [[0, 0], [255, 1], [200, 100], [100, 200], [7, 7], [0, 255]].each do |a, b|
    memory = fill(0 => [0x1a, instruction, 0xf6, 0x01, 0x00, 0xf0], 0x0100 => [0xf0],
                  10 => [a, b])
    log = run(WithCarry.new, memory)
    jumped = log.last[0] == DECODE && log[-2][2] == 0x0100
    raise "#{a}, #{b}" unless jumped == rule.call(a, b)
  end
end
puts 'ok'
