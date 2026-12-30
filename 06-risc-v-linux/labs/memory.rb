require_relative 'pins'

mem = RV::Memory.new('ram', size: 64)
f = RV::Funct3
edge(mem, rst: 1)
edge(mem, rst: 0, mem_write: 1, mem_read: 0, addr: 8,
          write_data: 0x7f80_80ff, funct3: f::WORD)

reads = [[8, f::BYTE, 0xffff_ffff], [8, f::BYTE_U, 255],
         [8, f::HALF, 0xffff_80ff], [8, f::HALF_U, 0x80ff],
         [9, f::BYTE_U, 0x80], [11, f::BYTE_U, 0x7f]]
reads.each do |addr, width, want|
  drive(mem, mem_read: 1, mem_write: 0, addr: addr, funct3: width)
  raise unless mem.get_output(:read_data) == want
end

drive(mem, addr: 8, funct3: f::WORD, mem_read: 1, mem_write: 1,
           write_data: 0x1122_3344)
drive(mem, clk: 1)
raise unless mem.get_output(:read_data) == 0x7f80_80ff
drive(mem, clk: 0, mem_write: 0)
raise unless mem.get_output(:read_data) == 0x1122_3344

edge(mem, addr: 9, mem_write: 1, mem_read: 0,
          write_data: 0xabcd, funct3: f::BYTE)
raise unless mem.read_word(8) == 0x1122_cd44
raise unless mem.read_word(8 + 64) == mem.read_word(8)
puts format('word at 8 = %08x', mem.read_word(8))
