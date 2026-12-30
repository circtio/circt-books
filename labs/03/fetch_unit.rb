require_relative 'fetch'

class FetchUnit < CIRCT::HDL::Component
  input :clk
  input :rst
  input :rdy
  input :start
  input :base, width: 16
  input :reply, width: 8
  output :pc, width: 16
  output :opcode, width: 8
  output :operand, width: 16
  output :state, width: 8
  output :load_pc
  output :write_mem
  output :grab
  output :lo
  output :hi
  instance :stream, FetchPath
  instance :dec, Dec
  instance :ctl, CU
  port :clk => [[:stream, :clk], [:ctl, :clk]]
  port :rst => [[:stream, :rst], [:ctl, :rst]]
  port :rdy => [:ctl, :rdy]
  port :reply => [:stream, :data_in]
  port :base => [:stream, :addr_in]
  port :start => [:stream, :load]
  port [:stream, :pc] => :pc
  port [:stream, :operand] => :operand
  port [:stream, :opcode] => :opcode
  port :opcode => [:dec, :opcode]
  %i[addr_mode instr_type branch_cond is_read is_write is_rmw
     writes_reg is_status_op].each do |pin|
    port [:dec, pin] => [:ctl, pin]
  end
  port [:ctl, :pc_inc] => [:stream, :inc]
  port [:ctl, :state] => :state
  port [:ctl, :pc_load] => :load_pc
  port [:ctl, :mem_write] => :write_mem
  {load_opcode: :grab, load_operand_lo: :lo,
   load_operand_hi: :hi}.each do |pin, tap|
    port [:ctl, pin] => tap
    port tap => [:stream, pin]
  end
end

unit = FetchUnit.new('stream')
unit.cache_combinational_behavior!(static_expressions: true)
reset(unit, base: START, start: 0, rdy: 1, reply: 0)
6.times { |i| edge(unit, start: i == 5 ? 1 : 0) }
states = []
7.times do
  pc, s, g, l, h, wr, jump = sample(unit, :pc, :state, :grab,
                                   :lo, :hi, :write_mem, :load_pc)
  raise if g + l + h > 1
  states << s
  puts format('%04X %02X %d%d%d %d %d', pc, s, g, l, h, wr, jump)
  edge(unit, start: 0, reply: IMAGE.fetch(pc - START))
end
raise unless states == [1, 2, 3, 4, 14, 15, 8]
raise unless sample(unit, :opcode, :operand, :pc) == [0x20, 0x8006, 0x8003]
