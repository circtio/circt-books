require_relative '05_connect'

# The control registers: what to do if something happens, and what has
# happened. The numbers are the same as in the model.
class Csr < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  # An instruction reads or changes one
  input :number, width: 12
  input :write
  input :other, width: 32
  input :how, width: 2           # 1: write, 2: set bits, 3: clear bits
  output :value, width: 32
  output :allowed
  # A program is called away, and goes back
  input :trap
  input :cause, width: 6         # the highest bit says it's an interrupt
  input :tval, width: 32
  input :pc, width: 32
  output :target, width: 32
  input :mret
  input :sret
  output :back, width: 32
  input :retired                 # an instruction has been finished
  # From outside
  input :timer_irq
  input :device_irq, width: 2    # for M, and for S
  input :time, width: 64
  # Is there an interrupt that may come through?
  output :irq
  output :irq_cause, width: 6
  output :irq_waiting
  output :mode, width: 2         # 0: user, 1: supervisor, 3: machine
  # For whoever translates the addresses
  output :data_mode, width: 2
  output :satp, width: 32
  output :sum
  output :mxr

  KEEPS = {
    # The bits of mstatus
    mie: 1, mpie: 1,
    mpp: 2, sie: 1, spie: 1, spp: 1, mprv: 1, sees_user: 1, sees_code: 1,
    # Whole registers
    mtvec: 32, mscratch: 32, mepc: 32, mcause: 32, mtval: 32,
    stvec: 32, sscratch: 32, sepc: 32, scause: 32, stval: 32, medeleg: 16, mideleg: 12,
    allow_irq: 12,
    soft: 12, m_open: 3, s_open: 3,
    paging: 1, root: 20,
    cycles: 64, instructions: 64
  }
  wires KEEPS
  wires new_value: 32, mstatus: 32
  wires pending: 12
  wires to_s: 1, sstatus: 32

  behavior do
    zeros = ->(width) { lit(0, width: width) }
    mstatus <= cat(zeros.(12), sees_code, sees_user, mprv, zeros.(4), mpp, zeros.(2), spp,
                   mpie, zeros.(1), spie, zeros.(1), mie, zeros.(1), sie, zeros.(1))
    sstatus <= mstatus & 0xc0122
    pending <= soft | cat(device_irq[0], zeros.(1), device_irq[1], zeros.(1), timer_irq, zeros.(7))

    table = {
      0x300 => mstatus, 0x305 => mtvec, 0x340 => mscratch, 0x341 => mepc, 0x342 => mcause, 0x343 => mtval,
      0x304 => cat(zeros.(20), allow_irq), 0x344 => cat(zeros.(20), pending),
      0x100 => sstatus, 0x105 => stvec, 0x140 => sscratch, 0x141 => sepc, 0x142 => scause, 0x143 => stval,
      0x104 => cat(zeros.(20), allow_irq & mideleg), 0x144 => cat(zeros.(20), pending & mideleg),
      0x302 => cat(zeros.(16), medeleg), 0x303 => cat(zeros.(20), mideleg),
      0x306 => cat(zeros.(29), m_open), 0x106 => cat(zeros.(29), s_open),
      0xc00 => cycles[31..0], 0xc01 => time[31..0], 0xc02 => instructions[31..0],
      0xc80 => cycles[63..32], 0xc81 => time[63..32], 0xc82 => instructions[63..32],
      0x301 => lit(0x40141105, width: 32),
      0x310 => zeros.(32), 0xf11 => zeros.(32), 0xf12 => zeros.(32), 0xf13 => zeros.(32),
      0x180 => satp,
      0xb00 => cycles[31..0], 0xb02 => instructions[31..0],
      0xb80 => cycles[63..32], 0xb82 => instructions[63..32], 0xf14 => zeros.(32)
    }
    value <= case_select(number, table, default: zeros.(32))
    exists = case_select(number, table.transform_values { lit(1, width: 1) }, default: zeros.(1))
    # Two bits of the number say which mode may use it. The counters can
    # be opened for the modes below.
    which = number[1..0]
    open = ((mode == 3) | (m_open >> which)[0]) & ((mode != 0) | (s_open >> which)[0])
    allowed <= exists & (mode >= number[9..8]) & ((number[11..8] != 0xc) | open)
    # Only the bits that a program has set itself are kept in soft.
    changing = mux((number == 0x344) | (number == 0x144), cat(zeros.(20), soft), value)
    new_value <= case_select(how, {1 => other, 2 => changing | other}, default: changing & ~other)

    # An interrupt goes to M or to S. A mode above can't be interrupted by
    # one below, and one below can't forbid the one above.
    active = local(:active, pending & allow_irq, width: 12)
    m_ready = (mode != 3) | mie
    s_ready = (mode == 0) | ((mode == 1) & sie)
    for_m = local(:for_m, active & ~mideleg & m_ready.replicate(12), width: 12)
    for_s = local(:for_s, active & mideleg & s_ready.replicate(12), width: 12)
    chosen = local(:chosen, mux(for_m != 0, for_m, for_s), width: 12)
    irq <= (chosen != 0)
    irq_waiting <= (active != 0)
    first = [11, 7, 9, 1].reverse.reduce(lit(5, width: 4)) do |rest, n|
      mux(chosen[n], lit(n, width: 4), rest)
    end
    irq_cause <= cat(lit(0b10, width: 2), first)

    # Who's called? M can hand things down to S with a list.
    listed = mux(cause[5], (mideleg >> cause[3..0])[0], (medeleg >> cause[3..0])[0])
    to_s <= (mode != 3) & listed
    target <= mux(to_s, stvec, mtvec)
    back <= mux(mret, mepc, sepc)
    # M can look at the memory with the eyes of somebody else.
    data_mode <= mux(mprv, mpp, mode)
    satp <= cat(paging, zeros.(11), root)
    sum <= sees_user
    mxr <= sees_code
  end

  sequential clock: :clk, reset: :rst, reset_values: {mode: 3, **KEEPS.transform_values { 0 }} do
    v = new_value
    at = ->(which) { write & (number == which) }
    no = lit(0, width: 1)
    yes = lit(1, width: 1)
    full_cause = cat(cause[5], lit(0, width: 26), cause[4..0])
    aligned = cat(v[31..2], lit(0, width: 2))
    even = cat(v[31..1], no)
    m_trap = trap & ~to_s
    s_trap = trap & to_s
    status = at.(0x300)
    either = status | at.(0x100)

    mode <= mux(m_trap, lit(3, width: 2), mux(s_trap, lit(1, width: 2),
            mux(mret, mpp, mux(sret, cat(no, spp), mode))))
    # Being called: remember where and why, and allow no interrupts.
    mie <= mux(m_trap, no, mux(mret, mpie, mux(status, v[3], mie)))
    mpie <= mux(m_trap, mie, mux(mret, yes, mux(status, v[7], mpie)))
    mpp <= mux(m_trap, mode, mux(mret, lit(0, width: 2),
           mux(status & (v[12..11] != 2), v[12..11], mpp)))
    sie <= mux(s_trap, no, mux(sret, spie, mux(either, v[1], sie)))
    spie <= mux(s_trap, sie, mux(sret, yes, mux(either, v[5], spie)))
    spp <= mux(s_trap, mode[0], mux(sret, no, mux(either, v[8], spp)))
    mprv <= mux((mret & (mpp != 3)) | sret, no, mux(status, v[17], mprv))
    sees_user <= mux(either, v[18], sees_user)
    sees_code <= mux(either, v[19], sees_code)
    mepc <= mux(m_trap, pc, mux(at.(0x341), even, mepc))
    mcause <= mux(m_trap, full_cause, mux(at.(0x342), v, mcause))
    mtval <= mux(m_trap, tval, mux(at.(0x343), v, mtval))
    sepc <= mux(s_trap, pc, mux(at.(0x141), even, sepc))
    scause <= mux(s_trap, full_cause, mux(at.(0x142), v, scause))
    stval <= mux(s_trap, tval, mux(at.(0x143), v, stval))
    stvec <= mux(at.(0x105), aligned, stvec)
    sscratch <= mux(at.(0x140), v, sscratch)
    medeleg <= mux(at.(0x302), v[15..0] & 0xb3ff, medeleg)
    mideleg <= mux(at.(0x303), v[11..0] & 0x222, mideleg)
    soft <= mux(at.(0x344), v[11..0] & 0x222,
            mux(at.(0x144), (soft & ~(mideleg & 2)) | (v[11..0] & mideleg & 2), soft))
    m_open <= mux(at.(0x306), v[2..0], m_open)
    s_open <= mux(at.(0x106), v[2..0], s_open)
    paging <= mux(at.(0x180), v[31], paging)
    root <= mux(at.(0x180), v[19..0], root)

    mtvec <= mux(at.(0x305), aligned, mtvec)
    mscratch <= mux(at.(0x340), v, mscratch)
    allow_irq <= mux(at.(0x304), v[11..0] & 0xaaa,
                 mux(at.(0x104), (allow_irq & ~mideleg) | (v[11..0] & mideleg), allow_irq))
    cycles <= (cycles + 1)[63..0]
    instructions <= (instructions + retired)[63..0]
  end
end
