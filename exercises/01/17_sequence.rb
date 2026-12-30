require_relative '../../labs/01/12_clock'

# States: 0 puts 0 in R1, 1 puts 1 in R0, then 2 and 3 take turns:
# 2: R1 <- R1 + R0    3: R0 <- R0 + R1
class Steps < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :rst
  output :state, width: 2
  output :load
  output :dst, width: 3
  output :imm, width: 8

  sequential clock: :clk, reset: :rst, reset_values: {state: 0} do
    state <= mux(state == lit(3, width: 2), lit(2, width: 2),
                 (state + lit(1, width: 2))[1..0])
  end

  behavior do
    load <= ~state[1]
    dst <= cat(lit(0, width: 2), ~state[0])
    imm <= cat(lit(0, width: 7), state[0])
  end
end

class Sequence < CIRCT::Component
  input :clk
  input :rst
  output :answer, width: 8
  wire :we
  wire :zero
  wire :left, width: 3
  wire :right, width: 3
  wire :op, width: 4

  instance :steps, Steps
  instance :file, H::RegisterFile
  instance :alu, H::ALU, width: 8
  instance :choose, H::Mux2, width: 8
  port :clk => [[:steps, :clk], [:file, :clk]]
  port :rst => [:steps, :rst]
  port :we => [:file, :we]
  port :left => [:file, :raddr1]
  port :right => [:file, :raddr2]
  port [:steps, :dst] => [:file, :waddr]
  port [:file, :rdata1] => [:alu, :a]
  port [:file, :rdata2] => [:alu, :b]
  port :op => [:alu, :op]
  port :zero => [:alu, :cin]
  port [:alu, :result] => [:choose, :a]
  port [:steps, :imm] => [:choose, :b]
  port [:steps, :load] => [:choose, :sel]
  port [:choose, :y] => [:file, :wdata]
  port [:choose, :y] => :answer

  behavior do
    we <= ~rst
    zero <= lit(0, width: 1)
    left <= lit(0, width: 3)
    right <= lit(1, width: 3)
    op <= lit(0, width: 4)
  end
end

unit = Sequence.new
edge(unit, rst: 1)
drive(unit, rst: 0)
edge(unit) { check(unit, answer: 0) }
seen = []
15.times { edge(unit) { seen << unit.get_output(:answer) } }
puts seen.join(' ')
