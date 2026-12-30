require_relative 'pins'

bank = MOS::Registers.new('bank')
reset(bank)
raise unless sample(bank, :a, :x, :y) == [0, 0, 0]
edge(bank, load_a: 1, load_x: 0, load_y: 0, data_in: 0x7f)
edge(bank, load_a: 0, load_x: 1, load_y: 1, data_in: 3)
edge(bank, load_x: 0, load_y: 0, data_in: 0xff)
raise unless sample(bank, :a, :x, :y) == [127, 3, 3]
drive(bank, rst: 1)
raise unless sample(bank, :a, :x, :y) == [0, 0, 0]

pc = MOS::ProgramCounter.new('pc')
reset(pc)
raise unless pc.get_output(:pc) == 0xfffc
[[0, 0, 0xfffc], [0, 1, 0xfffd], [1, 0, 0x8002],
 [1, 1, 0x8003]].each do |load, inc, want|
  edge(pc, load: load, inc: inc, addr_in: 0x8002)
  actual = pc.get_output(:pc)
  raise unless actual == want
  puts format('load=%d inc=%d PC=%04X', load, inc, actual)
end
edge(pc, addr_in: 0xffff)
raise unless sample(pc, :pc, :pc_hi, :pc_lo) == [0, 0, 0]

sp = MOS::StackPointer.new('sp')
reset(sp)
raise unless sample(sp, :sp, :addr, :addr_plus1) == [0xfd, 0x1fd, 0x1fe]
edge(sp, load: 1, dec: 1, inc: 1, data_in: 0)
raise unless sp.get_output(:sp).zero?
edge(sp, load: 0)
raise unless sample(sp, :sp, :addr, :addr_plus1) == [255, 0x1ff, 0x100]
edge(sp, dec: 0)
raise unless sp.get_output(:sp).zero?
puts 'Stack wrapped within page one'
