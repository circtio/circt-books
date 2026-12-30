require_relative 'pins'

def disk_unit
  board = Apple::Apple2.new('slot6')
  board.load_disk_boot_rom([0xa9, 0x35])
  board.load_disk_track(17, [0xd5, 0xaa, 0x96])
  d = board.disk_controller
  drive(d, clk_14m: 0, reset: 1, clk_2m: 0, pre_phase_zero: 0, a: 0,
        io_select: 0, device_select: 0, d_in: 0,
        ram_we: 0, ram_write_addr: 0, ram_di: 0)
  pulse(d)
  drive(d, reset: 0)
  d
end

def slot_edge(disk)
  drive(disk, clk_2m: 0)
  pulse(disk)
  data = disk.get_output(:d_out)
  drive(disk, clk_2m: 1)
  pulse(disk)
  data
end

def access(disk, address)
  drive(disk, a: address, device_select: 1, pre_phase_zero: 1)
  slot_edge(disk)
end

if __FILE__ == $PROGRAM_NAME
  d = disk_unit
  raise 'reset head' unless d.get_output(:track) == 17
  drive(d, io_select: 1, a: 0xc601)
  raise 'slot ROM' unless d.get_output(:d_out) == 0x35
  drive(d, io_select: 0)
  access(d, 0xc0e9)
  raise 'drive 1' unless outs(d, :d1_active, :d2_active) == [1, 0]
  access(d, 0xc0eb)
  raise 'drive 2' unless outs(d, :d1_active, :d2_active) == [0, 1]
  data = 5.times.map { access(d, 0xc0ec) }
  puts data.map { |byte| '%02X' % byte }.join(' ')
  raise 'stream' unless data == [0xd5, 0, 0xaa, 0, 0x96]
  access(d, 0xc0e8)
  raise 'motor off' unless d.get_output(:d2_active) == 0

  d = disk_unit
  access(d, 0xc0ed)
  access(d, 0xc0ef)
  raise 'Q6, Q7' unless [probe(d, :q6), probe(d, :q7)] == [1, 1]
  raise 'ungated' unless access(d, 0xc0ec) == 0xd5
  drive(d, ram_we: 1, ram_write_addr: 1, ram_di: 0xb7)
  pulse(d)
  drive(d, ram_we: 0)
  raise 'loader' unless d.read_track_byte(1, track_num: 17) == 0xb7

  d = disk_unit
  63.times { slot_edge(d) }
  raise 'early tick' unless probe(d, :track_byte_addr).zero?
  slot_edge(d)
  raise 'late tick' unless probe(d, :track_byte_addr) == 1
  d.write_reg(:track_byte_addr, 0x33fe)
  access(d, 0xc0ec)
  raise 'wrap' unless probe(d, :track_byte_addr).zero?

  d = disk_unit
  positions = [probe(d, :phase)]
  [0xc0e7, 0xc0e6, 0xc0e5].each do |address|
    access(d, address)
    pulse(d)
    positions << probe(d, :phase)
  end
  p positions, positions.map { |x| x >> 2 }
  raise 'head motion' unless positions == [70, 72, 72, 70]
end
