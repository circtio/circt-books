require_relative 'checksum'

class DisplayPort < HD::SequentialComponent
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 16
  input :wr
  input :byte, width: 8
  output :valid
  output :offset, width: 11
  output :ascii, width: 8
  sequential clock: :clk, reset: :rst,
             reset_values: {valid: 0, offset: 0, ascii: 0} do
    in_range = (addr >= lit(0x800, width: 16)) & (addr < lit(0xf80, width: 16))
    hit = wr & in_range
    valid <= hit
    offset <= mux(hit, addr[10..0], offset)
    ascii <= mux(hit, byte, ascii)
  end
end

class Console8 < HD::Component
  input :clk
  input :rst
  output :done
  output :valid
  output :offset, width: 11
  output :ascii, width: 8
  instance :board, Board8
  instance :tap, DisplayPort
  port :clk => [[:board, :clk], [:tap, :clk]]
  port :rst => [[:board, :rst], [:tap, :rst]]
  port [:board, :halted] => :done
  port [:board, :mem_write_en] => [:tap, :wr]
  port [:board, :mem_addr] => [:tap, :addr]
  port [:board, :mem_data_out] => [:tap, :byte]
  port [:tap, :valid] => :valid
  port [:tap, :offset] => :offset
  port [:tap, :ascii] => :ascii

  def start(code)
    @board.install(code)
    edge(self, rst: 1)
    drive(self, rst: 0, clk: 0)
  end
end

tap = DisplayPort.new('test')
edge(tap, rst: 1)
[0x7ff, 0x800, 0xf7f, 0xf80].each do |address|
  edge(tap, rst: 0, addr: address, wr: 1, byte: 90)
  expected = (0x800...0xf80).cover?(address) ? 1 : 0
  raise 'decode' unless tap.get_output(:valid) == expected
end

machine = Console8.new('display')
machine.start(checksum)
events = []
64.times do |t|
  edge(machine)
  valid, cell, char = read(machine, :valid, :offset, :ascii)
  events << [t + 1, *cell.divmod(80), char.chr] if valid == 1
  break if machine.get_output(:done) == 1
end
p events
raise 'output' unless events == [[54, 10, 10, 'Y']]
raise 'halt' unless machine.get_output(:done) == 1
