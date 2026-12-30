require_relative 'echo'

class ExecuteProbe < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :inst, width: 32
  input :rs1, width: 32
  input :rs2, width: 32
  output :result, width: 32
  output :take
  wire :use_imm
  wire :branch
  wire :condition
  wire :imm, width: 32
  wire :right, width: 32

  instance :decode, RV::Decoder
  instance :immediate, RV::ImmGen
  instance :op, RV::ALU
  instance :cmp, RV::BranchCond
  port :inst => [[:decode, :inst], [:immediate, :inst]]
  port [:decode, :alu_src] => :use_imm
  port [:decode, :alu_op] => [:op, :op]
  port [:decode, :branch] => :branch
  port [:decode, :funct3] => [:cmp, :funct3]
  port [:immediate, :imm] => :imm
  port :rs1 => [[:op, :a], [:cmp, :rs1_data]]
  port :rs2 => [:cmp, :rs2_data]
  port :right => [:op, :b]
  port [:op, :result] => :result
  port [:cmp, :branch_taken] => :condition
  behavior do
    right <= mux(use_imm, imm, rs2)
    take <= branch & condition
  end
end

probe = ExecuteProbe.new('path')
cases = [
  [echo[1], UART, 0, UART + 5],
  [echo[2], 0x61, 0, 1],
  [A.sra(1, 2, 3), 0x8000_0000, 33, 0xc000_0000],
  [A.sh2add(1, 2, 3), 3, 0x40, 0x103],
  [A.mulh(1, 2, 3), 0xffff_ffff, 2, 0xffff_ffff],
  [A.div(1, 2, 3), 0xffff_fff9, 3, 0xffff_fffe],
  [A.rem(1, 2, 3), 0xffff_fff9, 3, 0xffff_ffff],
  [A.div(1, 2, 3), 7, 0, 0xffff_ffff],
  [A.div(1, 2, 3), 0x8000_0000, 0xffff_ffff, 0x8000_0000]
]
cases.each do |word, a, b, want|
  drive(probe, inst: word, rs1: a, rs2: b)
  raise word.to_s(16) unless sample(probe, :result, :take) == [want, 0]
end
[A.blt(2, 3, -8), A.bltu(2, 3, -8)].each_with_index do |word, i|
  drive(probe, inst: word, rs1: 0xffff_ffff, rs2: 1)
  raise unless probe.get_output(:take) == 1 - i
end
puts '9 datapath cases and 2 branch decisions passed'
