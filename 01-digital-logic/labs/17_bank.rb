require_relative '12_clock'

class BankALU < CIRCT::Component
  input :clk
  input :we
  input :load
  input :dst, width: 3
  input :left, width: 3
  input :right, width: 3
  input :op, width: 4
  input :imm, width: 8
  output :x, width: 8
  output :y, width: 8
  output :result, width: 8
  wire :zero

  instance :bank, H::RegisterFile
  instance :func, H::ALU, width: 8
  instance :select, H::Mux2, width: 8
  port :clk => [:bank, :clk]
  port :we => [:bank, :we]
  port :dst => [:bank, :waddr]
  port :left => [:bank, :raddr1]
  port :right => [:bank, :raddr2]
  port [:bank, :rdata1] => :x
  port [:bank, :rdata2] => :y
  port [:bank, :rdata1] => [:func, :a]
  port [:bank, :rdata2] => [:func, :b]
  port :op => [:func, :op]
  port :zero => [:func, :cin]
  port [:func, :result] => [:select, :a]
  port :imm => [:select, :b]
  port :load => [:select, :sel]
  port [:select, :y] => [:bank, :wdata]
  port [:select, :y] => :result

  behavior { zero <= lit(0, width: 1) }
end

u = BankALU.new('bank_test')
edge(u, we: 1, load: 1, dst: 0, left: 0, right: 1, op: 0, imm: 0xf8)
edge(u, dst: 1, imm: 0x19)
check(u, x: 0xf8, y: 0x19)
edge(u, load: 0, dst: 0) { check(u, result: 0x11) }
check(u, x: 0x11, result: 0x2a)
edge(u) { check(u, result: 0x2a) }
check(u, x: 0x2a, result: 0x43)
edge(u, we: 0, op: H::ALU::OP_XOR)
check(u, x: 0x2a, result: 0x33)
puts 'R0 = 2A, R1 = 19, XOR = 33'

drive(u, op: H::ALU::OP_ADD, right: 0)
check(u, x: 0x2a, y: 0x2a, result: 0x54)
edge(u, we: 1, dst: 7)
drive(u, we: 0, left: 7, right: 1)
check(u, x: 0x54, y: 0x19, result: 0x6d)
puts 'R7 = R0 + R0 = 54'
