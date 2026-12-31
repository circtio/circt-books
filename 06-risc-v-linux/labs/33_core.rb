require_relative '13_registers'
require_relative '05_alu'
require_relative '32_decoder'
require_relative '33_fetch'
require_relative '16_muldiv'
require_relative '29_csr'
require_relative '33_expand'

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
  input :i_nothing               # there's no memory at this address
  input :i_fault                 # that page isn't allowed
  # Where the numbers are
  output :d_look, width: 32
  output :d_want
  output :d_addr, width: 32
  output :d_store
  output :d_changes              # will there be a store at the end?
  output :d_mask, width: 4
  output :d_out, width: 32
  input :d_word, width: 32
  input :d_ok
  input :d_nothing
  input :d_fault
  # fence.i: write everything back, then forget the instructions
  output :clean
  input :cleaned
  output :forget
  # From outside
  input :time, width: 64
  input :timer_irq
  input :device_irq, width: 2
  # For whoever translates the addresses
  output :mode, width: 2
  output :data_mode, width: 2
  output :satp, width: 32
  output :sum
  output :mxr
  output :forget_pages
  # For looking on
  output :done
  output :done_pc, width: 32
  output :done_rd, width: 5
  output :done_value, width: 32
  output :trapped

  wires waits: 1, go: 1

  # ---- F, fetch
  wires turn: 1, turn_to: 32, f_go: 1, f_pc: 32, f_inst: 32, f_guess: 32, learn: 1
  wires f_ready: 1
  wires f_bad: 1, i_bad: 1, f_short: 1, f_bad_at: 32
  connect :fetch, Fetch,
          clk: :clk, rst: :rst, start: :start, go: :f_go, turn: :turn, turn_to: :turn_to,
          look: :i_look,
          addr: :i_addr, word: :i_word, pc: :f_pc, inst: :f_inst, guess: :f_guess,
          ok: :i_ok, ready: :f_ready,
          bad: :i_bad, spoiled: :f_bad,
          bad_at: :f_bad_at, short: :f_short,
          learn: :learn, learn_pc: :x_pc, learn_to: :x_target, learn_taken: :x_taken

  # ---- D, decode
  D = {
    d_valid: 1, d_pc: 32,
    d_raw: 32, d_short: 1, d_bad_at: 32,
    d_guess: 32,
    d_bad: 1,
    d_page: 1
  }
  WANTS = {
    writes: 1, from_pc: 1, from_zero: 1, use_imm: 1, imm: 32, which: 3, other: 1,
    load: 1, store: 1,
    branch: 1, jal: 1, jalr: 1,
    late: 1,
    maths: 1,
    fence: 1,
    system: 1,
    atomic: 1
  }
  wires D
  # What the decoder says about it. (d_store is taken: that's a pin.)
  wires WANTS.transform_keys { |name| :"is_#{name}" }
  wires d_rs1: 5, d_rs2: 5, d_a: 32, d_b: 32
  wires d_reads_a: 1, d_reads_b: 1
  wires d_legal: 1
  wires d_inst: 32, d_half: 16, d_long: 32
  connect :expand, Expand, short: :d_half, long: :d_long
  connect :decoder, Decoder, inst: :d_inst, legal: :d_legal, reads_a: :d_reads_a,
          reads_b: :d_reads_b, **WANTS.keys.to_h { |name| [name, :"is_#{name}"] }
  connect :registers, Registers, clk: :clk, writes: :w_writes, rd: :w_rd, value: :w_value,
                                 rs1: :d_rs1, rs2: :d_rs2, a: :d_a, b: :d_b

  # ---- X, execute
  X = {
    x_valid: 1, x_pc: 32, x_inst: 32, x_a: 32, x_b: 32,
    x_guess: 32,
    x_trap: 1, x_cause: 6, x_tval: 32,
    x_short: 1,
    **WANTS.transform_keys { |name| :"x_#{name}" }
  }
  wires X
  wires x_left: 32, x_right: 32, x_result: 32, x_equal: 1, x_less: 1, x_below: 1
  wires x_now_a: 32, x_now_b: 32
  wires x_taken: 1, x_target: 32, x_after: 32, x_turn: 1
  wires x_next: 32
  wires x_crooked: 1
  connect :alu, Alu, a: :x_left, b: :x_right, which: :x_which, other: :x_other,
                     result: :x_result, equal: :x_equal, less: :x_less, below: :x_below

  # ---- M, memory
  M_WANTS = {
    writes: 1, load: 1, store: 1,
    maths: 1,
    fence: 1,
    system: 1,
    atomic: 1
  }
  M = {
    m_valid: 1, m_pc: 32, m_inst: 32, m_result: 32, m_b: 32,
    m_a: 32,
    m_trap: 1, m_cause: 6, m_tval: 32,
    m_short: 1,
    **M_WANTS.transform_keys { |name| :"m_#{name}" }
  }
  wires M
  wires m_value: 32
  wires m_f3: 3, m_ready: 1, m_works: 1, maths_want: 1, maths_result: 32, maths_ok: 1
  connect :muldiv, MulDiv, clk: :clk, rst: :rst, want: :maths_want, which: :m_f3, a: :m_a, b: :m_b,
                           result: :maths_result, ok: :maths_ok
  wires m_turn: 1, m_after: 32
  wires m_traps: 1, m_cause_now: 6, m_tval_now: 32, ends: 1, succeeds: 1
  wires csr_number: 12, csr_write: 1, csr_other: 32, csr_how: 2, csr_value: 32, csr_allowed: 1,
        csr_trap: 1, csr_target: 32, csr_mret: 1, csr_back: 32
  wires irq: 1, irq_cause: 6, irq_waiting: 1
  wires csr_sret: 1
  connect :csr, Csr,
          clk: :clk, rst: :rst, number: :csr_number, write: :csr_write, other: :csr_other,
          how: :csr_how, value: :csr_value, allowed: :csr_allowed,
          trap: :csr_trap, cause: :m_cause_now, tval: :m_tval_now, pc: :m_pc, target: :csr_target,
          mret: :csr_mret, back: :csr_back, retired: :succeeds,
          timer_irq: :timer_irq, irq: :irq, irq_cause: :irq_cause, irq_waiting: :irq_waiting,
          time: :time, device_irq: :device_irq, sret: :csr_sret, mode: :mode,
          data_mode: :data_mode, satp: :satp, sum: :sum, mxr: :mxr
  # An atomic instruction reads first and writes in a second step.
  ATOMIC = {second: 1, m_old: 32, reserved: 1, reserved_at: 30}
  wires ATOMIC
  wires m_lr: 1, m_sc: 1, m_amo: 1, m_holds: 1

  # ---- W, write
  W = {w_writes: 1, w_rd: 5, w_value: 32}
  wires W

  behavior do
    # ---- F
    f_go <= go & ~waits
    i_bad <= i_nothing | i_fault

    # ---- D
    d_half <= d_raw[15..0]
    d_inst <= mux(d_short, d_long, d_raw)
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
    x_after <= x_pc + mux(x_short, lit(2, width: 32), lit(4, width: 32))
    x_next <= mux(x_taken, x_target, x_after)
    x_turn <= x_valid & ~x_trap & (x_next != x_guess)
    learn <= go & x_valid & ~x_trap & ~m_turn & (x_branch | x_jal | x_jalr)
    # A word has to be at a multiple of 4, and a half at a multiple of 2.
    moves = x_load | x_store | x_atomic
    x_crooked <= moves & (((x_f3[1..0] == 1) & x_result[0]) |
                          ((x_f3[1..0] == 2) & (x_result[1..0] != 0)))

    # ---- M: the memory
    f3 = m_inst[14..12]
    f5 = m_inst[31..27]
    lane = m_result[1..0]
    m_works <= m_valid & ~m_trap
    d_addr <= m_result
    d_look <= mux(go, x_result, m_result)
    m_lr <= m_atomic & (f5 == 2)
    m_sc <= m_atomic & (f5 == 3)
    m_amo <= m_atomic & ~m_lr & ~m_sc
    m_holds <= reserved & (reserved_at == m_result[31..2])
    d_want <= m_works & (m_load | m_store | m_lr | m_amo | (m_sc & m_holds))
    d_store <= m_store | m_sc | (m_amo & second)
    d_changes <= m_store | m_sc | m_amo
    d_mask <= case_select(f3[1..0], {
      0 => lit(1, width: 4) << lane,
      1 => mux(lane[1], lit(0b1100, width: 4), lit(0b0011, width: 4))
    }, default: lit(0b1111, width: 4))
    stored = case_select(f3[1..0], {
      0 => m_b[7..0].replicate(4), 1 => m_b[15..0].replicate(2)
    }, default: m_b)
    # The smaller one of two? Bit 3 of f5 says that they have no sign.
    smaller = mux((m_old[31] == m_b[31]) | f5[3], m_old < m_b, m_old[31])
    changed = case_select(f5, {
      0 => m_old + m_b, 1 => m_b, 4 => m_old ^ m_b, 8 => m_old | m_b, 12 => m_old & m_b
    }, default: mux(smaller ^ f5[2], m_old, m_b))
    d_out <= mux(m_amo, changed, stored)
    byte = case_select(lane, {
      0 => d_word[7..0], 1 => d_word[15..8], 2 => d_word[23..16]
    }, default: d_word[31..24])
    half = mux(lane[1], d_word[31..16], d_word[15..0])
    loaded = case_select(f3, {
      0 => cat(byte[7].replicate(24), byte), 1 => cat(half[15].replicate(16), half),
      4 => cat(lit(0, width: 24), byte), 5 => cat(lit(0, width: 16), half)
    }, default: d_word)
    m_value <= mux(m_load | m_lr, loaded, mux(m_amo, m_old,
               mux(m_sc, cat(lit(0, width: 31), ~m_holds),
               mux(m_maths, maths_result, mux(m_system, csr_value, m_result)))))

    # ---- M: instructions for the one in charge
    asks = local(:asks, m_works & m_system, width: 1)
    alone = asks & (f3 == 0)
    number = m_inst[31..20]
    ecall = alone & (number == 0) & ~m_inst[25]
    ebreak = alone & (number == 1)
    mret = alone & (number == 0x302)
    sret = alone & (number == 0x102)
    wfi = alone & (number == 0x105)
    fence_pages = alone & (m_inst[31..25] == 9)
    is_csr = asks & (f3 != 0)
    csr_number <= number
    csr_how <= f3[1..0]
    csr_other <= mux(f3[2], cat(lit(0, width: 27), m_inst[19..15]), m_a)
    # Setting or clearing no bit at all doesn't count as writing.
    writes = is_csr & ((f3[1..0] == 1) | (m_inst[19..15] != 0))
    refused = (is_csr & (~csr_allowed | (writes & (number[11..10] == 3)))) |
              (mret & (mode != 3)) | ((sret | wfi | fence_pages) & (mode == 0))

    fails = d_want & (d_nothing | d_fault)
    # Does the program have to be called away, and why?
    m_traps <= m_valid & (m_trap | ecall | ebreak | refused | fails)
    why = ->(n) { lit(n, width: 6) }
    failed = mux(d_fault, mux(d_changes, why.(15), why.(13)), mux(d_changes, why.(7), why.(5)))
    called = cat(lit(2, width: 4), mode)
    m_cause_now <= mux(m_trap, m_cause, mux(ecall, called, mux(ebreak, why.(3),
                   mux(refused, why.(2), failed))))
    m_tval_now <= mux(m_trap, m_tval, mux(fails, m_result, mux(ebreak, m_pc,
                  mux(refused, m_inst, lit(0, width: 32)))))

    # ---- Does everybody have to wait?
    m_f3 <= f3
    maths_want <= m_works & m_maths
    fence_code = m_works & m_fence & f3[0]
    m_ready <= m_traps | ((~maths_want | maths_ok) & (~d_want | (d_ok & (~m_amo | second))) &
                          (~fence_code | cleaned) & (~wfi | irq_waiting))
    go <= ~m_valid | m_ready
    ends <= m_valid & m_ready
    succeeds <= ends & ~m_traps
    clean <= fence_code & ~cleaned
    forget <= succeeds & fence_code
    csr_trap <= ends & m_traps
    csr_mret <= succeeds & mret
    csr_write <= succeeds & writes

    # After any of these, what's been fetched already is of no use.
    csr_sret <= succeeds & sret
    m_turn <= m_valid & (m_traps | mret | sret | is_csr | fence_code | fence_pages)
    following = m_pc + mux(m_short, lit(2, width: 32), lit(4, width: 32))
    m_after <= mux(m_traps, csr_target, mux(mret | sret, csr_back, following))
    # A page that was missing may be there when we come back.
    page_fault = m_traps & ((m_cause_now == 12) | (m_cause_now == 13) | (m_cause_now == 15))
    forget_pages <= ends & (page_fault | (~m_traps & (fence_pages | (writes & (number == 0x180)))))
    turn <= go & (m_turn | x_turn)
    turn_to <= mux(m_turn, m_after, x_next)

    # ---- W
    done_rd <= mux(w_writes, w_rd, lit(0, width: 5))
    done_value <= w_value
  end

  # ---- From one stage to the next
  LAST = {done: 0, done_pc: 0, trapped: 0}
  sequential clock: :clk, reset: :rst,
             reset_values: {**D, **X, **M, **W, **ATOMIC, **LAST}.transform_values { 0 } do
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
    move.(f_go, d_pc: f_pc, d_raw: f_inst, d_guess: f_guess, d_bad: f_bad, d_page: i_fault,
                d_bad_at: f_bad_at, d_short: f_short)
    # D to X
    move.(go, x_valid: d_valid & ~waits & ~wrong, x_pc: d_pc, x_inst: d_inst, x_a: d_a, x_b: d_b,
              x_guess: d_guess)
    bad_fetch = mux(d_page, lit(12, width: 6), lit(1, width: 6))
    move.(go, x_trap: d_bad | ~d_legal, x_cause: mux(d_bad, bad_fetch, lit(2, width: 6)),
              x_tval: mux(d_bad, d_bad_at, d_inst), x_short: d_short)
    WANTS.each_key { |name| move.(go, "x_#{name}": send(:"is_#{name}")) }
    # X to M
    move.(go, m_valid: x_valid & ~m_turn, m_pc: x_pc, m_inst: x_inst, m_a: x_now_a, m_b: x_now_b,
              m_result: mux(x_jal | x_jalr, x_after, x_result))
    crooked = mux(x_load | (x_atomic & (x_inst[31..27] == 2)), lit(4, width: 6), lit(6, width: 6))
    # An interrupt takes the place of an instruction.
    move.(go, m_trap: irq | x_trap | x_crooked,
              m_cause: mux(irq, irq_cause, mux(x_trap, x_cause, crooked)),
              m_tval: mux(irq, lit(0, width: 32), mux(x_trap, x_tval, x_result)))
    move.(go, m_short: x_short)
    M_WANTS.each_key { |name| move.(go, "m_#{name}": send(:"x_#{name}")) }
    # The two steps of an atomic instruction, and the reservation
    read = m_amo & d_ok & ~second & ~m_traps
    second <= read | (second & ~go)
    m_old <= mux(read, d_word, m_old)
    keeps = reserved & ~(ends & (m_traps | m_sc | csr_mret | csr_sret))
    reserved <= (succeeds & m_lr) | keeps
    reserved_at <= mux(succeeds & m_lr, m_result[31..2], reserved_at)
    # M to W
    move.(go, w_writes: succeeds & m_writes, w_rd: m_inst[11..7], w_value: m_value)
    done <= succeeds
    trapped <= csr_trap
    done_pc <= m_pc
  end
end
