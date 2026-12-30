require_relative '10_clock'

rom = H::ROM.new('firmware', contents: [0xf8, 0x19, 0x19])
drive(rom, addr: 0, en: 0)
check(rom, dout: 0)
ram = H::RAM.new('scratch')
[0xf8, 0x19, 0x19].each_with_index do |value, i|
  drive(rom, addr: i, en: 1)
  check(rom, dout: value)
  edge(ram, we: 1, addr: i, din: rom.get_output(:dout)) do
    check(ram, dout: 0)
  end
  check(ram, dout: value)
  drive(ram, clk: 1, din: 0xff)
  check(ram, dout: value)
end
edge(ram, we: 0, addr: 0, din: 0)
check(ram, dout: 0xf8)
drive(ram, addr: 2)
check(ram, dout: 0x19)
p 3.times.map { |i| ram.read_mem(i) }
rom.load_contents([0xaa, 0xbb], 255)
raise 'wrap' unless [rom.read_mem(255), rom.read_mem(0)] == [0xaa, 0xbb]
puts 'Host load wrapped at address 255'

image = [0x11] + [0] * 254 + [0x22, 0x33]
full = H::ROM.new('long', contents: image)
drive(full, addr: 255, en: 1)
check(full, dout: 0x22)
drive(full, addr: 0)
check(full, dout: 0x11)
puts 'Constructor discarded byte 257'
