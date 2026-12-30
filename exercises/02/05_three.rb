require_relative '../../labs/02/02_path'
require_relative '../../labs/02/03_decoder'
require_relative '../../labs/02/05_bench'

class ThreePieces < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :mem_data_in, width: 8
  output :mem_addr, width: 16
  output :mem_data_out, width: 8
  output :mem_read_en
  output :mem_write_en
  output :state_out, width: 8
  output :acc_out, width: 8
  output :zero_flag_out
  output :halted
  wire :pc, width: 16
  wire :ir, width: 8
  wire :data, width: 8
  wire :state, width: 8
  wire :box, width: 4
  wire :keep_ir
  wire :keep_data
  wire :acc, width: 8

  instance :decoder, Decoder
  instance :control, Controller
  instance :path, Path
  port :clk => [[:control, :clk], [:path, :clk]]
  port :rst => [[:control, :rst], [:path, :rst]]
  port :ir => [:decoder, :ir]
  port :data => [:path, :data]
  port [:decoder, :box] => :box
  port [:decoder, :job] => [:path, :job]
  port [:decoder, :loads] => [:path, :loads]
  port [:decoder, :reads] => [:control, :reads]
  port [:decoder, :stores] => [:control, :stores]
  port [:decoder, :stops] => [:control, :stops]
  port [:control, :write_a] => [:path, :write_a]
  port [:control, :state] => :state
  port [:control, :keep_ir] => :keep_ir
  port [:control, :keep_data] => :keep_data
  port [:control, :mem_read] => :mem_read_en
  port [:control, :mem_write] => :mem_write_en
  port [:control, :halted] => :halted
  port [:path, :acc] => :acc
  port [:path, :z] => :zero_flag_out

  behavior do
    mem_addr <= mux((state == READ) | (state == WRITE), box, pc)
    state_out <= state
    mem_data_out <= acc
    acc_out <= acc
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {pc: 0, ir: 0, data: 0} do
    pc <= mux(keep_ir, pc + 1, pc)
    ir <= mux(keep_ir, mem_data_in, ir)
    data <= mux(keep_data, mem_data_in, data)
  end
end

memory = fill(0 => [0x1a, 0x3b, 0x3c, 0x2d, 0x4d, 0xf0], 10 => [0xf8, 0x19, 0x19])
match(ThreePieces.new, memory)
raise 'wrong sum' unless memory[13] == 42
puts 'ok'
