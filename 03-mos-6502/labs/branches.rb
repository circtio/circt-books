require_relative 'board'

[0x10, 0x30, 0x50, 0x70, 0x90, 0xb0, 0xd0, 0xf0].each_with_index do |op, n|
  bit = [7, 6, 0, 1].fetch(n / 2)
  [0, 1].each do |v|
    p0 = 0x20 | (v << bit)
    b = boot([0xa9, p0, 0x48, 0x28, op, 0xf8], 0x8100)
    20.times do
      break if sample(b, :sync, :reg_pc) == [1, 0x8104]
      edge(b)
    end
    raise unless sample(b, :sync, :reg_pc, :reg_p) == [1, 0x8104, p0]
    taken = v == (n & 1)
    steps = taken ? 5 : 4
    steps.times { edge(b) }
    want = taken ? 0x80fe : 0x8106
    raise unless sample(b, :sync, :reg_pc, :reg_p) == [1, want, p0]
    puts format('%02X P=%02X %d %04X', op, p0, steps, want)
  end
end
