require_relative 'vector'
require_relative 'image'

class Board < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :run
  output :addr, width: 16
  output :rw
  output :reply, width: 8
  output :byte, width: 8
  output :phase, width: 3
  output :request, width: 16
  wire :active
  wire :high
  wire :low
  wire :blank, width: 8

  instance :cpu, MOS::CPU
  instance :boot, VectorPort
  instance :mem, MOS::Memory
  port :active => [[:cpu, :clk], [:boot, :clk], [:mem, :clk]]
  port :rst => [[:cpu, :rst], [:boot, :rst]]
  port :high => [[:cpu, :rdy], [:cpu, :irq], [:cpu, :nmi], [:mem, :cs]]
  %i[a x y sp].each do |reg|
    port :low => [:cpu, :"ext_#{reg}_load_en"]
    port :blank => [:cpu, :"ext_#{reg}_load_data"]
  end
  port [:cpu, :addr] => :request
  port :request => [:boot, :request]
  port [:boot, :addr] => :addr
  port :addr => [:mem, :addr]
  port [:cpu, :rw] => :rw
  port :rw => [:mem, :rw]
  port [:cpu, :data_out] => :byte
  port :byte => [:mem, :data_in]
  port [:mem, :data_out] => :reply
  port :reply => [[:boot, :data], [:cpu, :data_in]]
  port [:boot, :load_pc] => [:cpu, :ext_pc_load_en]
  port [:boot, :target] => [:cpu, :ext_pc_load_data]
  port [:boot, :phase] => :phase

  MOS::CPU._port_defs.each do |p|
    next unless p[:direction] == :out
    name = p[:name]
    next if [:addr, :rw, :data_out].include?(name)
    output name, width: p[:width]
    port [:cpu, name] => name
  end
  behavior do
    active <= clk & run
    high <= lit(1, width: 1)
    low <= lit(0, width: 1)
    blank <= lit(0, width: 8)
  end
  attr_reader :mem
end

def boot(bytes = IMAGE, origin = START)
  board = Board.new('board')
  board.cache_combinational_behavior!(static_expressions: true)
  board.mem.load_program(bytes, origin)
  board.mem.set_reset_vector(origin)
  yield board.mem if block_given?
  reset(board, run: 1)
  6.times do |k|
    raise 'vector' unless board.get_output(:addr) == (k == 5 ? 0xfffd : 0xfffc)
    edge(board)
  end
  raise 'first fetch' unless sample(board, :reg_pc, :sync) == [origin, 1]
  board
end

if __FILE__ == $PROGRAM_NAME
  b = boot { |m| m.load_program(VALUES, DATA_BASE) }
  100.times do |n|
    break if b.get_output(:halted) == 1
    addr, rw, data, a = sample(b, :addr, :rw, :byte, :reg_a)
    puts format('%d %04X %02X %02X', n, addr, data, a) if rw == 0
    edge(b)
  end
  status = sample(b, :halted, :cycle_count, :reg_a, :reg_x)
  raise 'CPU' unless status == [1, 98, 42, 3]
  p status
  raise 'result' unless b.mem.read(0x40) == 42
end
