require_relative 'pins'

BUS8 = %i[mem_addr mem_read_en mem_write_en mem_data_out]
OBSERVE8 = %i[pc_out state_out acc_out zero_flag_out sp_out halted]

class Socket8
  attr_reader :chip, :ram, :count

  def initialize(image)
    raise 'size' unless image.size <= 65_536
    raise 'byte' unless image.all? { |x| x.is_a?(Integer) && x.between?(0, 255) }
    @ram = Array.new(65_536, 0)
    @ram[0, image.length] = image
    @chip = Core::CPU.new('cpu').cache_combinational_behavior!
    edge(@chip, rst: 1, mem_data_in: 0)
    drive(@chip, rst: 0, clk: 0)
    @count = 0
  end

  def sample
    read(chip, *OBSERVE8, *BUS8)
  end

  def step_clock
    addr, rd, wr, byte = read(chip, *BUS8)
    raise 'bus conflict' if (rd & wr) == 1
    reply = rd == 1 ? ram.fetch(addr) : 0
    reply = yield(addr, reply) if block_given? && rd == 1
    edge(chip, mem_data_in: reply)
    ram[addr] = byte if wr == 1
    drive(chip, clk: 0)
    @count += 1
  end

  def run(maximum)
    records = []
    maximum.times do
      records << sample
      return records if records.last[5] == 1
      step_clock
    end
    raise "no halt in #{maximum} samples"
  end
end

if $PROGRAM_NAME == __FILE__
  bench = Socket8.new([0xf9, 2, 1])
  bench.ram[0x0201, 3] = [0xa0, 0x7b, 0xf0]
  12.times do
    x = bench.chip
    internal = %i[instruction_reg operand_lo operand_hi operand_16]
    row = read(x, :state_out, :pc_out, :mem_addr)
    row += internal.map { |k| wire(x, k) }
    puts row.map { |v| '%04X' % v }.join(' ')
    bench.step_clock
  end
  raise 'routing' unless read(bench.chip, :acc_out, :halted) == [123, 1]
end
