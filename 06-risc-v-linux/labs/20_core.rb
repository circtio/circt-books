require_relative '13_registers'
require_relative '05_alu'
require_relative '20_decoder'
require_relative '19_fetch'
require_relative '16_muldiv'

# A processor with five stages: fetch, decode, execute, memory, write.
# The first letter of a name says in which stage the value is used.
class Core < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :start, width: 32
  # Where the instructions are
  output :i_look, width: 32      # what will be wanted in the next tick
  output :i_addr, width: 32
  input :i_word, width: 32
  input :i_ok
  # Where the numbers are
  output :d_look, width: 32
  output :d_want
  output :d_addr, width: 32
  output :d_store
  output :d_mask, width: 4
  output :d_out, width: 32
  input :d_word, width: 32
  input :d_ok
  # fence.i: write everything back, then forget the instructions
  output :clean
  input :cleaned
  output :forget
  # For looking on
  output :done
  output :done_pc, width: 32
  output :done_rd, width: 5
  output :done_value, width: 32

  wires waits: 1, go: 1

  # ---- F, fetch
  wires turn: 1, turn_to: 32, f_go: 1, f_pc: 32, f_inst: 32, f_guess: 32, learn: 1
  wires f_ready: 1
  connect :fetch, Fetch,
          clk: :clk, rst: :rst, start: :start, go: :f_go, turn: :turn, turn_to: :turn_to,
          look: :i_look,
          addr: :i_addr, word: :i_word, pc: :f_pc, inst: :f_inst, guess: :f_guess,
          ok: :i_ok, ready: :f_ready,
          learn: :learn, learn_pc: :x_pc, learn_to: :x_target, learn_taken: :x_taken

  # ---- D, decode
  D = {
    d_valid: 1, d_pc: 32,
    d_inst: 32,
    d_guess: 32
  }
  WANTS = {
    writes: 1, from_pc: 1, from_zero: 1, use_imm: 1, imm: 32, which: 3, other: 1,
    load: 1, store: 1,
    branch: 1, jal: 1, jalr: 1,
    late: 1,
    maths: 1,
    fence: 1
  }
  wires D
  # What the decoder says about it. (d_store is taken: that's a pin.)
  wires WANTS.transform_keys { |name| :"is_#{name}" }
  wires d_rs1: 5, d_rs2: 5, d_a: 32, d_b: 32
  wires d_reads_a: 1, d_reads_b: 1
  connect :decoder, Decoder, inst: :d_inst, reads_a: :d_reads_a, reads_b: :d_reads_b,
          **WANTS.keys.to_h { |name| [name, :"is_#{name}"] }
  connect :registers, Registers, clk: :clk, writes: :w_writes, rd: :w_rd, value: :w_value,
                                 rs1: :d_rs1, rs2: :d_rs2, a: :d_a, b: :d_b

  # ---- X, execute
  X = {
    x_valid: 1, x_pc: 32, x_inst: 32, x_a: 32, x_b: 32,
    x_guess: 32,
    **WANTS.transform_keys { |name| :"x_#{name}" }
  }
  wires X
  wires x_left: 32, x_right: 32, x_result: 32, x_equal: 1, x_less: 1, x_below: 1
  wires x_now_a: 32, x_now_b: 32
  wires x_taken: 1, x_target: 32, x_after: 32, x_turn: 1
  wires x_next: 32
  connect :alu, Alu, a: :x_left, b: :x_right, which: :x_which, other: :x_other,
                     result: :x_result, equal: :x_equal, less: :x_less, below: :x_below

  # ---- M, memory
  M_WANTS = {
    writes: 1, load: 1, store: 1,
    maths: 1,
    fence: 1
  }
  M = {
    m_valid: 1, m_pc: 32, m_inst: 32, m_result: 32, m_b: 32,
    m_a: 32,
    **M_WANTS.transform_keys { |name| :"m_#{name}" }
  }
  wires M
  wires m_value: 32
  wires m_f3: 3, m_ready: 1, m_works: 1, maths_want: 1, maths_result: 32, maths_ok: 1
  connect :muldiv, MulDiv, clk: :clk, rst: :rst, want: :maths_want, which: :m_f3, a: :m_a, b: :m_b,
                           result: :maths_result, ok: :maths_ok
  wires m_turn: 1, m_after: 32

  # ---- W, write
  W = {w_writes: 1, w_rd: 5, w_value: 32}
  wires W

  behavior do
    # ---- F
    f_go <= go & ~waits

    # ---- D
    d_rs1 <= d_inst[19..15]
    d_rs2 <= d_inst[24..20]
    # A value that comes from M is too late for the next instruction.
    x_rd = x_inst[11..7]
    needs = (d_reads_a & (d_rs1 == x_rd)) | (d_reads_b & (d_rs2 == x_rd))
    waits <= d_valid & x_valid & x_writes & x_late & (x_rd != 0) & needs

    # ---- X
    # Is there a newer value than the one that was read in D?
    m_rd = m_inst[11..7]
    newest = lambda do |rs, old|
      in_m = m_valid & m_writes & (m_rd == rs)
      in_w = w_writes & (w_rd == rs)
      mux((rs != 0) & in_m, m_result, mux((rs != 0) & in_w, w_value, old))
    end
    x_now_a <= newest.(x_inst[19..15], x_a)
    x_now_b <= newest.(x_inst[24..20], x_b)
    x_left <= mux(x_from_pc, x_pc, mux(x_from_zero, lit(0, width: 32), x_now_a))
    x_right <= mux(x_use_imm, x_imm, x_now_b)
    # Where does it go on after this instruction?
    x_f3 = x_inst[14..12]
    truth = case_select(x_f3[2..1], {0 => x_equal, 2 => x_less}, default: x_below)
    x_taken <= x_jal | x_jalr | (x_branch & (truth ^ x_f3[0]))
    x_target <= mux(x_jalr, cat(x_result[31..1], lit(0, width: 1)), x_pc + x_imm)
    x_after <= x_pc + 4
    x_next <= mux(x_taken, x_target, x_after)
    x_turn <= x_valid & (x_next != x_guess)
    turn <= go & (m_turn | x_turn)
    turn_to <= mux(m_turn, m_after, x_next)
    learn <= go & x_valid & ~m_turn & (x_branch | x_jal | x_jalr)

    # ---- M: the memory
    f3 = m_inst[14..12]
    lane = m_result[1..0]
    m_works <= m_valid
    d_addr <= m_result
    d_look <= mux(go, x_result, m_result)
    d_want <= m_works & (m_load | m_store)
    d_store <= m_works & m_store
    d_mask <= case_select(f3[1..0], {
      0 => lit(1, width: 4) << lane,
      1 => mux(lane[1], lit(0b1100, width: 4), lit(0b0011, width: 4))
    }, default: lit(0b1111, width: 4))
    stored = case_select(f3[1..0], {
      0 => m_b[7..0].replicate(4), 1 => m_b[15..0].replicate(2)
    }, default: m_b)
    d_out <= stored
    byte = case_select(lane, {
      0 => d_word[7..0], 1 => d_word[15..8], 2 => d_word[23..16]
    }, default: d_word[31..24])
    half = mux(lane[1], d_word[31..16], d_word[15..0])
    loaded = case_select(f3, {
      0 => cat(byte[7].replicate(24), byte), 1 => cat(half[15].replicate(16), half),
      4 => cat(lit(0, width: 24), byte), 5 => cat(lit(0, width: 16), half)
    }, default: d_word)
    m_value <= mux(m_load, loaded, mux(m_maths, maths_result, m_result))

    # ---- Does everybody have to wait?
    m_f3 <= f3
    maths_want <= m_works & m_maths
    fence_code = m_works & m_fence & f3[0]
    m_ready <= (~maths_want | maths_ok) & (~d_want | d_ok) & (~fence_code | cleaned)
    go <= ~m_valid | m_ready
    clean <= fence_code & ~cleaned
    forget <= go & fence_code
    m_turn <= fence_code
    m_after <= m_pc + 4

    # ---- W
    done_rd <= mux(w_writes, w_rd, lit(0, width: 5))
    done_value <= w_value
  end

  # ---- From one stage to the next
  LAST = {done: 0, done_pc: 0}
  sequential clock: :clk, reset: :rst,
             reset_values: {**D, **X, **M, **W, **LAST}.transform_values { 0 } do
    # If a stage may go on, its registers take the new values.
    move = lambda do |may, news|
      news.each do |name, new|
        reg = send(name)
        reg <= mux(may, new, reg)
      end
    end
    # F to D. What was fetched on the wrong path is thrown away.
    wrong = m_turn | x_turn
    move.(go, d_valid: ~wrong & mux(waits, d_valid, f_ready))
    move.(f_go, d_pc: f_pc, d_inst: f_inst, d_guess: f_guess)
    # D to X
    move.(go, x_valid: d_valid & ~waits & ~wrong, x_pc: d_pc, x_inst: d_inst, x_a: d_a, x_b: d_b,
              x_guess: d_guess)
    WANTS.each_key { |name| move.(go, "x_#{name}": send(:"is_#{name}")) }
    # X to M
    move.(go, m_valid: x_valid & ~m_turn, m_pc: x_pc, m_inst: x_inst, m_a: x_now_a, m_b: x_now_b,
              m_result: mux(x_jal | x_jalr, x_after, x_result))
    M_WANTS.each_key { |name| move.(go, "m_#{name}": send(:"x_#{name}")) }
    # M to W
    ready = m_valid & m_ready
    move.(go, w_writes: ready & m_writes, w_rd: m_inst[11..7], w_value: m_value)
    done <= ready
    done_pc <= m_pc
  end
end
