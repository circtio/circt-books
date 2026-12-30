require_relative 'echo'
require 'circt/examples/riscv/hdl/pipeline/cpu'

class FetchInterlock < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :address, width: 32
  input :word, width: 32
  input :load
  input :destination, width: 5
  input :redirect
  output :held
  output :bubble
  output :decoded, width: 32
  output :pc, width: 32
  wire :stop
  wire :squash
  wire :id_word, width: 32
  wire :next_address, width: 32
  wire :zero
  wire :zero_index, width: 5

  instance :stage, RV::Pipeline::IF_ID_Reg
  instance :decode, RV::Decoder
  instance :detect, RV::Pipeline::HazardUnit
  port :clk => [:stage, :clk]
  port :rst => [:stage, :rst]
  port :address => [:stage, :pc_in]
  port :next_address => [:stage, :pc_plus4_in]
  port :word => [:stage, :inst_in]
  port :zero => [[:stage, :inst_page_fault_in], [:detect, :jump],
                 [:detect, :mem_mem_read]]
  port :zero_index => [:detect, :mem_rd_addr]
  port [:stage, :pc_out] => :pc
  port [:stage, :inst_out] => :id_word
  port :id_word => [:decode, :inst]
  port [:decode, :rs1] => [:detect, :id_rs1_addr]
  port [:decode, :rs2] => [:detect, :id_rs2_addr]
  port :load => [:detect, :ex_mem_read]
  port :destination => [:detect, :ex_rd_addr]
  port :redirect => [:detect, :branch_taken]
  port [:detect, :stall] => :stop
  port [:detect, :flush_if_id] => :squash
  port [:detect, :flush_id_ex] => :bubble
  port :stop => [:stage, :stall]
  port :squash => [:stage, :flush]
  behavior do
    zero <= lit(0, width: 1)
    zero_index <= lit(0, width: 5)
    next_address <= address + lit(4, width: 32)
    decoded <= id_word
    held <= stop
  end
end

f = FetchInterlock.new('front')
edge(f, rst: 1)
edge(f, rst: 0, address: 8, word: echo[2])
drive(f, address: 12, word: echo[3], destination: 1, load: 1)
raise unless sample(f, :held, :bubble) == [1, 1]
edge(f)
raise unless sample(f, :pc, :decoded) == [8, echo[2]]
edge(f, load: 0)
raise unless sample(f, :pc, :decoded) == [12, echo[3]]
drive(f, load: 1, redirect: 1)
raise unless sample(f, :held, :bubble) == [0, 1]
edge(f)
raise unless sample(f, :pc, :decoded) == [0, 0]
puts 'hold, advance, flush'
