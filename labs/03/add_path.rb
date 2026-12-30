require_relative 'image'

class AddPath < CIRCT::HDL::Component
  input :clk
  input :rst
  input :take
  input :byte, width: 8
  input :op, width: 4
  input :load_p
  input :new_p, width: 8
  output :a, width: 8
  output :p, width: 8
  output :candidate, width: 8

  instance :regs, MOS::Registers
  instance :calc, MOS::ALU
  instance :flags, MOS::StatusRegister
  port :clk => [[:regs, :clk], [:flags, :clk]]
  port :rst => [[:regs, :rst], [:flags, :rst]]
  port :take => [[:regs, :load_a], [:flags, :load_flags]]
  port :load_p => [:flags, :load_all]
  port :new_p => [:flags, :data_in]
  port [:regs, :a] => :a
  port :a => [:calc, :a]
  port :byte => [:calc, :b]
  port :op => [:calc, :op]
  port [:calc, :result] => :candidate
  port :candidate => [:regs, :data_in]
  port [:flags, :p] => :p
  port [:flags, :c] => [:calc, :c_in]
  port [:flags, :d] => [:calc, :d_flag]
  %i[n v z c].each { |f| port [:calc, f] => [:flags, :"#{f}_in"] }
end

if __FILE__ == $PROGRAM_NAME
  path = AddPath.new('sum')
  reset(path, op: Dec::OP_ADC, load_p: 0, take: 0)
  raise unless sample(path, :a, :p) == [0, 0x24]
  states = VALUES.map do |byte|
    edge(path, byte: byte, take: 1) do
      printf "%02X + %02X -> %02X\n", path.get_output(:a), byte,
             path.get_output(:candidate)
    end
    sample(path, :a, :p)
  end
  raise states.inspect unless states == [[127, 0x24], [128, 0xe4], [42, 0x65]]
  drive(path, byte: 0)
  raise 'carry feedback' unless path.get_output(:candidate) == 43
  edge(path, take: 0, load_p: 1, new_p: 0xf7)
  raise unless sample(path, :a, :p) == [42, 0xe7]
  edge(path, take: 1, new_p: 0x10)
  raise 'priority' unless path.get_output(:p) == 0x20
end
