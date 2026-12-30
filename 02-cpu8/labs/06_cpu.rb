require_relative '05_bench'

class CPU < CIRCT::SequentialComponent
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
  output :pc_out, width: 16
  output :acc_out, width: 8
  output :zero_flag_out
  output :halted

  wire :state, width: 8
  wire :pc, width: 16
  wire :ir, width: 8
  wire :data, width: 8
  wire :acc, width: 8
  wire :z
  wire :job, width: 4
  wire :sum, width: 8
  wire :result, width: 8
  wire :next_state, width: 8
  wire :box, width: 4
  wire :write_a
  wire :load_pc

  instance :alu, H::ALU
  port :acc => [:alu, :a]
  port :data => [:alu, :b]
  port :job => [:alu, :op]
  port [:alu, :result] => :sum

  behavior do
    # The decoder
    code = ir[7..4]
    box <= ir[3..0]
    loads = code == 1
    stores = code == 2
    stops = ir == 0xf0
    reads = case_select(code, {1 => 1, 3 => 1, 4 => 1}, default: 0)
    job <= case_select(code, {4 => 1}, default: 0)
    jumps = case_select(code, {8 => z, 9 => ~z, 11 => 1}, default: 0)

    # The controller
    next_state <= case_select(state, {
      FETCH => DECODE,
      DECODE => mux(stops, HALT, mux(stores, WRITE, mux(reads, READ, EXECUTE))),
      READ => EXECUTE,
      HALT => HALT
    }, default: FETCH)
    write_a <= (state == EXECUTE) & reads
    load_pc <= (state == EXECUTE) & jumps

    # The road to the accumulator
    result <= mux(loads, data, sum)

    # The memory
    mem_addr <= mux((state == READ) | (state == WRITE), box, pc)
    mem_read_en <= (state == FETCH) | (state == READ)
    mem_write_en <= (state == WRITE)
    mem_data_out <= acc

    # For whoever is watching
    halted <= (state == HALT)
    state_out <= state
    pc_out <= pc
    acc_out <= acc
    zero_flag_out <= z
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {state: 0, pc: 0, ir: 0, data: 0, acc: 0, z: 0} do
    state <= next_state
    pc <= mux(state == FETCH, pc + 1, mux(load_pc, box, pc))
    ir <= mux(state == FETCH, mem_data_in, ir)
    data <= mux(state == READ, mem_data_in, data)
    acc <= mux(write_a, result, acc)
    z <= mux(write_a, result == 0, z)
  end
end
