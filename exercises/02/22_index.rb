require_relative 'change'

# F4 b: X = b.   F5: X = X + 1.   F7 h l: A = the box at h l + X.
change('12_cpu.rb', 'Indexed', [
  ["  wire :z\n", "  wire :z\n  wire :x, width: 8\n"],
  ['0xf9 => 3, 0xfa => 3', '0xf9 => 3, 0xfa => 3, 0xf4 => 2, 0xf7 => 3'],
  ['loads = code == 1', 'loads = (code == 1) | (ir == 0xf7)'],
  ['OPERAND2 => mux(far, POINT_HI, EXECUTE)',
   'OPERAND2 => mux(far, POINT_HI, mux(ir == 0xf7, READ, EXECUTE))'],
  ['READ => box, WRITE => box,',
   'READ => mux(ir == 0xf7, (cat(op1, op2) + x)[15..0], box), ' \
   'WRITE => box,'],
  ['z: 0} do', 'z: 0, x: 0} do'],
  ["    acc <= mux(write_a, result, acc)\n",
   "    acc <= mux(write_a, result, acc)\n" \
   "    set_x = (state == EXECUTE) & (ir == 0xf4)\n" \
   "    add_x = (state == EXECUTE) & (ir == 0xf5)\n" \
   "    x <= mux(set_x, op1, mux(add_x, x + 1, x))\n"]
])
one = 2
total = 3
left = 4
byte = 5
start = [0xa0, 1, 0x20 + one, 0xa0, 0, 0x20 + total, 0xf4, 0]
loop = [
  0xf7, 0x03, 0x00,    # A = the box at 0300 + X
  0x20 + byte, 0x10 + total, 0x30 + byte, 0x20 + total,
  0xf5,                # X = X + 1
  0x10 + left, 0x40 + one, 0x20 + left,
  0xfa, 0x00, 0x28,    # again, unless that was the last
  0xf0
]
cost = [3, 4].map do |length|
  list = (1..length).to_a
  memory = fill(0 => [0xf9, 0x00, 0x20], 0x20 => start + loop,
                0x0300 => list, left => [length])
  log = run(Indexed.new, memory)
  raise 'wrong sum' unless memory[total] == list.sum
  log.length
end
puts "#{cost[1] - cost[0]} cycles for each byte", 'ok'
