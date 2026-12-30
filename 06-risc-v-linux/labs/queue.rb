require_relative 'pins'
require_relative 'platform'

DESC = 0x2000
AVAIL = DESC + 8 * 16
USED = 0x3000
HEADER = 0x4000
BUFFER = 0x5000
STATUS = 0x6000

def descriptor(address, bytes, flags, following)
  [address, 0, bytes, flags | (following << 16)]
end

device = RV::VirtioBlk.new('disk')
edge(device, rst: 1)
drive(device, rst: 0, mem_read: 1, funct3: 2, addr: 0x1000_1004)
raise unless device.get_output(:read_data) == 2

with_board do |_board, cpu|
  payload = Array.new(512) { |i| (13 * i + 7) & 255 }
  cpu.load_virtio_disk(payload, offset: 512)
  cpu.load_data([0] * 6, AVAIL)
  cpu.load_data([0] * 18, USED)

  start = [
    A.lui(3, 0x10001), A.lw(10, 3, 0), A.lw(11, 3, 8),
    A.lw(15, 3, 4),
    A.sw(0, 3, 0x30), A.lw(12, 3, 0x34),
    A.addi(4, 0, 1), A.sw(4, 3, 0x70),
    A.addi(4, 0, 3), A.sw(4, 3, 0x70),
    A.addi(4, 0, 8), A.sw(4, 3, 0x38),
    A.lui(4, 1), A.sw(4, 3, 0x28),
    A.addi(4, 0, DESC >> 12), A.sw(4, 3, 0x40),
    A.addi(4, 0, 7), A.sw(4, 3, 0x70),
    *A.li(5, AVAIL), A.addi(6, 0, 0)
  ]
  notify = [
    A.addi(6, 6, 1), A.sh(6, 5, 2), A.sw(0, 3, 0x50),
    A.lw(13, 3, 0x60), A.sw(13, 3, 0x64), A.lw(14, 3, 0x60)
  ]
  cpu.load_program(start + notify * 4 + [A.jal(0, 0)])
  cpu.run_cycles(start.size)
  raise unless cpu.read_reg(15) == 1
  raise unless (10..12).map { |i| cpu.read_reg(i) } == [0x7472_6976, 2, 8]

  [[0, 1], [1, 2], [0, 2], [99, 2]].each_with_index do |(type, sector), i|
    cpu.load_data([type, 0, sector, 0], HEADER)
    cpu.load_data([0xff], STATUS)
    cpu.load_data([0] * 128, BUFFER) if type.zero?
    flags = type == 1 ? 1 : 3
    cpu.load_data(descriptor(HEADER, 16, 1, 1) +
                  descriptor(BUFFER, 512, flags, 2) +
                  descriptor(STATUS, 1, 2, 0), DESC)
    cpu.run_cycles(notify.size)
    used = cpu.read_data_word(USED) >> 16
    id = cpu.read_data_word(USED + 4 + 8 * i)
    len = cpu.read_data_word(USED + 8 + 8 * i)
    status = cpu.read_data_word(STATUS) & 255
    p [used, id, len, status]
    raise unless [cpu.read_reg(13), cpu.read_reg(14)] == [1, 0]
    raise unless [used, id] == [i + 1, 0]
    raise unless [len, status] == (type == 99 ? [0, 1] : [512, 0])
    words = 128.times.map { |j| cpu.read_data_word(BUFFER + 4 * j) }
    raise unless words.pack('V*').bytes == payload
  end
end
