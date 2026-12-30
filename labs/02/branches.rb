require_relative 'bus'

[0, 7].each do |a|
  [0x89, 0x99, 0xb9, 0xf8, 0xfa, 0xf9].each do |op|
    long = op >= 0xf8
    target = long ? 0x2345 : 9
    length = long ? 3 : 1
    code = [0xa0, a, op] + (long ? [0x23, 0x45] : []) + [0xf0]
    s = Socket8.new(code)
    s.ram[target] = 0xf0
    to = case op
         when 0x89, 0xf8 then a.zero?
         when 0x99, 0xfa then !a.zero?
         else true
         end
    records = s.run(16)
    pc = records.last[0]
    raise 'route' unless pc == (to ? target : 2 + length)
    raise 'changed Z' unless records.last[3] == (a.zero? ? 1 : 0)
    puts '%02X %d %04X %d' % [op, a, pc, s.count]
  end
end

# Jump to FFFF. An A0 at FFFF reads the F9 trampoline byte as immediate.
wrap = Socket8.new([0xf9, 0xff, 0xff])
wrap.ram[0xffff] = 0xa0
10.times { wrap.step_clock }
raise 'wrap' unless wrap.sample.first(3) == [1, 1, 0xf9]
p wrap.sample.first(3)
