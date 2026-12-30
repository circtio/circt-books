require_relative '12_cpu'

# The processor of Chapter 12, with an input that lets it wait.
class PatientCPU < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :mem_data_in, width: 8
  input :mem_ready
  output :mem_addr, width: 16
  output :mem_data_out, width: 8
  output :mem_read_en
  output :mem_write_en
  output :state_out, width: 8
  output :pc_out, width: 16
  output :acc_out, width: 8
  output :zero_flag_out
  output :sp_out, width: 8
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
  wire :stuck
  wire :sp, width: 8
  wire :op1, width: 8
  wire :op2, width: 8
  wire :hi, width: 8
  wire :lo, width: 8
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
      0x11 => 2, 0x21 => 2, 0xc0 => 2, 0xf1 => 2, 0xf3 => 2,
      0x10 => 3, 0x20 => 3, 0xf8 => 3, 0xf9 => 3, 0xfa => 3
    }, default: mux(now, 2, 1))
    box <= mux(length == 1, ir[3..0], op1)
    loads = code == 1
    stores = code == 2
    stops = ir == 0xf0
    works = ((code >= 3) & (code <= 7)) | (code == 0xe) | (ir == 0xf1)
    compares = ir == 0xf3
    calls = code == 0xc
    returns = code == 0xd
    far = (ir == 0x10) | (ir == 0x20)
    inverts = ir == 0xf2
    reads = loads | works | compares
    job <= case_select(ir, {0xf1 => 11, 0xf2 => 5, 0xf3 => 1},
                       default: case_select(code, {
                         4 => 1, 5 => 2, 6 => 3, 7 => 4, 0xe => 12
                       }, default: 0))
    jumps = case_select(ir, {0xf8 => z, 0xf9 => 1, 0xfa => ~z},
                        default: case_select(code, {
                          8 => z, 9 => ~z, 11 => 1, 12 => 1, 13 => 1
                        }, default: 0))

    # The controller
    refuse = (calls & (sp == 0)) | (returns & (sp == 0xff))
    work = mux(stops | refuse, HALT,
               mux(calls, PUSH, mux(returns, POP,
               mux(stores, WRITE, mux(reads, READ, EXECUTE)))))
    next_state <= case_select(state, {
      FETCH => DECODE,
      DECODE => mux(length == 1, work, OPERAND1),
      OPERAND1 => mux(length == 3, OPERAND2, work),
      OPERAND2 => mux(far, POINT_HI, EXECUTE),
      POINT_HI => POINT_LO,
      POINT_LO => mux(stores, WRITE_FAR, READ_FAR),
      READ_FAR => EXECUTE,
      PUSH => EXECUTE,
      POP => EXECUTE,
      READ => EXECUTE,
      HALT => HALT
    }, default: FETCH)
    changes_a = loads | now | works | inverts
    write_a <= (state == EXECUTE) & changes_a
    write_z <= (state == EXECUTE) & (changes_a | compares)
    load_pc <= (state == EXECUTE) & jumps
    target <= mux(returns, data, mux(length == 3, cat(op1, op2), box))

    # The road to the accumulator
    result <= mux(now, op1, mux(loads, data, sum))

    # The memory
    mem_addr <= case_select(state, {
      READ => box, WRITE => box,
      PUSH => sp, POP => sp + lit(1, width: 8),
      POINT_HI => op1, POINT_LO => op2,
      READ_FAR => cat(hi, lo), WRITE_FAR => cat(hi, lo)
    }, default: pc)
    fetching = (state == FETCH) | (state == OPERAND1) | (state == OPERAND2)
    pointing = (state == POINT_HI) | (state == POINT_LO)
    numbers = (state == READ) | (state == READ_FAR) | (state == POP)
    mem_read_en <= fetching | pointing | numbers
    mem_write_en <= (state == WRITE) | (state == WRITE_FAR) | (state == PUSH)
    stuck <= (mem_read_en | mem_write_en) & ~mem_ready
    mem_data_out <= mux(state == PUSH, pc[7..0], acc)

    # For whoever is watching
    halted <= (state == HALT)
    state_out <= state
    pc_out <= pc
    acc_out <= acc
    zero_flag_out <= z
    sp_out <= sp
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {state: 0, pc: 0, ir: 0, op1: 0, op2: 0,
                            hi: 0, lo: 0, data: 0, sp: 255, acc: 0, z: 0} do
    state <= mux(stuck, state, next_state)
    step = (state == FETCH) | (state == OPERAND1) | (state == OPERAND2)
    pc <= mux(step & ~stuck, pc + 1, mux(load_pc, target, pc))
    ir <= mux(state == FETCH, mem_data_in, ir)
    op1 <= mux(state == OPERAND1, mem_data_in, op1)
    op2 <= mux(state == OPERAND2, mem_data_in, op2)
    hi <= mux(state == POINT_HI, mem_data_in, hi)
    lo <= mux(state == POINT_LO, mem_data_in, lo)
    keep = (state == READ) | (state == READ_FAR) | (state == POP)
    data <= mux(keep, mem_data_in, data)
    sp <= mux(stuck, sp,
              mux(state == PUSH, sp - 1, mux(state == POP, sp + 1, sp)))
    acc <= mux(write_a, result, acc)
    z <= mux(write_z, result == 0, z)
  end
end
