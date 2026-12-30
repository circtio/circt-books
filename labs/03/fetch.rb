require_relative 'image'

class FetchPath < CIRCT::HDL::Component
  input :clk
  input :rst
  input :data_in, width: 8
  input :addr_in, width: 16
  input :load
  input :inc
  input :load_opcode
  input :load_operand_lo
  input :load_operand_hi
  output :pc, width: 16
  output :opcode, width: 8
  output :operand, width: 16

  instance :counter, MOS::ProgramCounter
  instance :ir, MOS::InstructionRegister
  port :clk => [[:counter, :clk], [:ir, :clk]]
  port :rst => [[:counter, :rst], [:ir, :rst]]
  %i[addr_in load inc].each { |name| port name => [:counter, name] }
  %i[data_in load_opcode load_operand_lo load_operand_hi].each do |name|
    port name => [:ir, name]
  end
  port [:counter, :pc] => :pc
  port [:ir, :opcode] => :opcode
  port [:ir, :operand] => :operand
end

if __FILE__ == $PROGRAM_NAME
  f = FetchPath.new('fetch')
  reset(f)
  edge(f, load: 1, inc: 0, addr_in: START)
  picks = %i[load_opcode load_operand_lo load_operand_hi]
  [0, 1, 2, 0, 1].each_with_index do |choice, i|
    index = f.get_output(:pc) - START
    selects = picks.to_h { |p| [p, p == picks[choice] ? 1 : 0] }
    edge(f, **selects, load: 0, inc: 1, data_in: IMAGE.fetch(index))
    pc, op, operand = sample(f, :pc, :opcode, :operand)
    puts format('%04X %02X %04X', pc, op, operand)
    raise if i == 2 && [pc, op, operand] != [0x8003, 0x20, 0x8006]
  end
  raise unless sample(f, :pc, :opcode, :operand) == [0x8005, 0x85, 0x8040]
end
