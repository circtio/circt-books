require_relative '05_bench'

OPERAND1 = 0x03
OPERAND2 = 0x04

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
  wire :op1, width: 8
  wire :op2, width: 8
  wire :length, width: 2
  wire :box, width: 8
  wire :write_a
  wire :write_z
  wire :load_pc
  wire :target, width: 16

  instance :alu, H::ALU
  port :acc => [:alu, :a]
  port :data => [:alu, :b]
  port :job => [:alu, :op]
  port [:alu, :result] => :sum

  behavior do
    # The decoder
    code = ir[7..4]
    now = code == 0xa
    length <= case_select(ir, {
      0x11 => 2, 0x21 => 2, 0xf1 => 2, 0xf3 => 2,
      0xf8 => 3, 0xf9 => 3, 0xfa => 3
    }, default: mux(now, 2, 1))
    box <= mux(length == 1, ir[3..0], op1)
    loads = code == 1
    stores = code == 2
    stops = ir == 0xf0
    works = ((code >= 3) & (code <= 7)) | (code == 0xe) | (ir == 0xf1)
    compares = ir == 0xf3
    inverts = ir == 0xf2
    reads = loads | works | compares
    job <= case_select(ir, {0xf1 => 11, 0xf2 => 5, 0xf3 => 1},
                       default: case_select(code, {
                         4 => 1, 5 => 2, 6 => 3, 7 => 4, 0xe => 12
                       }, default: 0))
    jumps = case_select(ir, {0xf8 => z, 0xf9 => 1, 0xfa => ~z},
                        default: case_select(code, {8 => z, 9 => ~z, 11 => 1},
                                             default: 0))

    # The controller
    work = mux(stops, HALT, mux(stores, WRITE, mux(reads, READ, EXECUTE)))
    next_state <= case_select(state, {
      FETCH => DECODE,
      DECODE => mux(length == 1, work, OPERAND1),
      OPERAND1 => mux(length == 3, OPERAND2, work),
      OPERAND2 => EXECUTE,
      READ => EXECUTE,
      HALT => HALT
    }, default: FETCH)
    changes_a = loads | now | works | inverts
    write_a <= (state == EXECUTE) & changes_a
    write_z <= (state == EXECUTE) & (changes_a | compares)
    load_pc <= (state == EXECUTE) & jumps
    target <= mux(length == 3, cat(op1, op2), box)

    # The road to the accumulator
    result <= mux(now, op1, mux(loads, data, sum))

    # The memory
    mem_addr <= mux((state == READ) | (state == WRITE), box, pc)
    fetching = (state == FETCH) | (state == OPERAND1) | (state == OPERAND2)
    mem_read_en <= fetching | (state == READ)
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
             reset_values: {state: 0, pc: 0, ir: 0, op1: 0, op2: 0,
                            data: 0, acc: 0, z: 0} do
    state <= next_state
    step = (state == FETCH) | (state == OPERAND1) | (state == OPERAND2)
    pc <= mux(step, pc + 1, mux(load_pc, target, pc))
    ir <= mux(state == FETCH, mem_data_in, ir)
    op1 <= mux(state == OPERAND1, mem_data_in, op1)
    op2 <= mux(state == OPERAND2, mem_data_in, op2)
    data <= mux(state == READ, mem_data_in, data)
    acc <= mux(write_a, result, acc)
    z <= mux(write_z, result == 0, z)
  end
end
