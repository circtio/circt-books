require_relative 'bus'

class Store64 < HD::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 65_536, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  async_read :dout, from: :bytes, addr: :addr

  def install(image)
    raise 'size' unless image.size <= 65_536
    image.each_with_index do |byte, i|
      raise 'byte' unless byte.is_a?(Integer) && byte.between?(0, 255)
      mem_write(:bytes, i, byte, 8)
    end
  end

  def cell(address)
    mem_read(:bytes, address)
  end
end

class Board8 < HD::Component
  input :clk
  input :rst
  instance :cpu, Core::CPU
  instance :storage, Store64
  port :clk => [[:cpu, :clk], [:storage, :clk]]
  port :rst => [:cpu, :rst]
  Core::CPU._port_defs.each do |spec|
    next unless spec[:direction] == :out
    name = spec.fetch(:name)
    output name, width: spec.fetch(:width)
    port [:cpu, name] => name
  end
  port :mem_addr => [:storage, :addr]
  port :mem_data_out => [:storage, :din]
  port :mem_write_en => [:storage, :we]
  port [:storage, :dout] => [:cpu, :mem_data_in]

  def install(image)
    cache_combinational_behavior!(static_expressions: true)
    @storage.install(image)
    edge(self, rst: 1)
    drive(self, rst: 0, clk: 0)
  end

  def cell(address)
    @storage.cell(address)
  end

  def collect(limit)
    samples = []
    limit.times do
      samples << read(self, *OBSERVE8, *BUS8)
      return samples if get_output(:halted) == 1
      edge(self)
    end
    raise 'no halt'
  end
end

if $PROGRAM_NAME == __FILE__
  image = [0xa0, 7, 0x2f, 0x3f, 0x2e, 0xf0]
  board = Board8.new('system')
  board.install(image)
  trace = board.collect(32)
  want = Socket8.new(image).run(32)
  raise 'trace differs' unless trace == want
  p [trace.size - 1, board.cell(15), board.cell(14)]
  raise 'sum' unless board.cell(14) == 14
end
