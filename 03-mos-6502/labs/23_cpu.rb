require_relative '09_decoder'

class CPU6502 < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  FETCH = 0
  SECOND = 1
  THIRD = 2
  READ = 3
  WRITE = 4
  INDEX = 5
  GUESS = 6
  HOP = 7
  FIX = 8
  CHANGE = 9
  BACK = 10
  POINT_LO = 11
  POINT_HI = 12
  JUMP_LO = 13
  JUMP_HI = 14
  PUSH_A = 15
  PUSH_P = 16
  PULL = 17
  PULL_A = 18
  PULL_P = 19
  PEEK = 20
  PUSH_HI = 21
  PUSH_LO = 22
  PULL_LO = 23
  PULL_HI = 24
  SKIP = 25
  VECTOR_LO = 26
  VECTOR_HI = 27

  input :clk
  input :rst
  input :enable
  input :ready
  input :irq_n
  input :nmi_n
  input :data_in, width: 8
  output :addr, width: 16
  output :data_out, width: 8
  output :rw
  output :sync
  output :a_out, width: 8
  output :x_out, width: 8
  output :y_out, width: 8
  output :s_out, width: 8
  output :p_out, width: 8
  output :pc_out, width: 16
  output :state_out, width: 5

  wire :state, width: 5
  wire :next_state, width: 5
  wire :pc, width: 16
  wire :code, width: 8
  wire :a, width: 8
  wire :x, width: 8
  wire :y, width: 8
  wire :s, width: 8
  %i[n v d i z c].each { |flag| wire flag }
  wire :data, width: 8
  wire :lo, width: 8
  wire :hi, width: 8
  wire :crossed
  wire :booting
  wire :forced
  wire :irq_seen
  wire :ask
  wire :nmi_seen
  wire :nmi_before
  wire :nmi_waiting
  wire :by_nmi

  # Wires that the block for the registers needs too
  wire :single
  wire :writing
  wire :index, width: 8
  wire :near, width: 9
  wire :hop, width: 9
  wire :stacked, width: 16
  wire :calls
  wire :returns
  wire :resumes
  wire :breaks
  wire :go

  instance :decoder, Decoder65
  port :code => [:decoder, :code]
  {way: 4, by_y: 1, stores: 1, changes: 1, to_a: 1, to_x: 1, to_y: 1, to_s: 1,
   sets_nz: 1, sets_c: 1, sets_v: 1, op: 4, left: 2, right: 3}.each do |name, bits|
    wire name, width: bits
    port [:decoder, name] => name
  end

  instance :alu, Alu65
  wire :alu_a, width: 8
  wire :alu_m, width: 8
  wire :result, width: 8
  %i[alu_n alu_v alu_z alu_c].each { |name| wire name }
  port :alu_a => [:alu, :a]
  port :alu_m => [:alu, :m]
  port :c => [:alu, :c]
  port :d => [:alu, :d]
  port :op => [:alu, :op]
  port [:alu, :result] => :result
  port [:alu, :n] => :alu_n
  port [:alu, :v] => :alu_v
  port [:alu, :z] => :alu_z
  port [:alu, :carry] => :alu_c

  behavior do
    single <= (way == IMPLIED)
    alu_a <= case_select(left, {1 => x, 2 => y}, default: a)
    alu_m <= case_select(right, {1 => a, 2 => x, 3 => y, 4 => s}, default: data)
    jumps = local(:jumps, code == 0x4c, width: 1)
    far = local(:far, code == 0x6c, width: 1)
    pushes_a = local(:pushes_a, code == 0x48, width: 1)
    pushes_p = local(:pushes_p, code == 0x08, width: 1)
    pulls_a = local(:pulls_a, code == 0x68, width: 1)
    pulls_p = local(:pulls_p, code == 0x28, width: 1)
    calls <= (code == 0x20)
    returns <= (code == 0x60)
    resumes <= (code == 0x40)
    breaks <= (code == 0x00)

    # Adding an index register to the low half of an address
    index <= mux(by_y, y, x)
    base = mux(state == POINT_HI, data, lo)
    near <= cat(lit(0, width: 1), base) + cat(lit(0, width: 1), index)

    # Branches
    flag = case_select(code[7..6], {0 => n, 1 => v, 2 => c}, default: z)
    take = local(:take, flag == code[5], width: 1)
    hop <= cat(lit(0, width: 1), pc[7..0]) + cat(lit(0, width: 1), lo)

    # What comes next?
    act = mux(stores, WRITE, READ)
    go_on = case_select(way, {
      ZERO => act,
      ZERO_I => INDEX,
      POINT_X => INDEX,
      POINT_Y => POINT_LO,
      ABSOLUTE => THIRD,
      ABSOLUTE_I => THIRD,
      RELATIVE => mux(take, HOP, FETCH)
    }, default: FETCH)
    special = mux(pushes_a, PUSH_A,
              mux(pushes_p, PUSH_P,
              mux(calls, PEEK,
              mux(breaks, PUSH_HI,
              mux(pulls_a | pulls_p | returns | resumes, PULL, go_on)))))
    next_state <= case_select(state, {
      FETCH => SECOND,
      SECOND => special,
      THIRD => mux(jumps | calls, FETCH,
               mux(far, JUMP_LO,
               mux(way == ABSOLUTE_I, GUESS, act))),
      INDEX => mux(way == POINT_X, POINT_LO, act),
      GUESS => mux(stores, WRITE,
               mux(changes | crossed, READ, FETCH)),
      READ => mux(changes, CHANGE, FETCH),
      CHANGE => BACK,
      HOP => mux(hop[8] ^ lo[7], FIX, FETCH),
      POINT_LO => POINT_HI,
      POINT_HI => mux(way == POINT_Y, GUESS, act),
      JUMP_LO => JUMP_HI,
      PULL => mux(returns, PULL_LO,
              mux(pulls_a, PULL_A, PULL_P)),
      PEEK => PUSH_HI,
      PUSH_HI => PUSH_LO,
      PUSH_LO => mux(calls, THIRD, PUSH_P),
      PUSH_P => mux(breaks, VECTOR_LO, FETCH),
      PULL_P => mux(resumes, PULL_LO, FETCH),
      PULL_LO => PULL_HI,
      PULL_HI => mux(resumes, FETCH, SKIP),
      VECTOR_LO => VECTOR_HI
    }, default: FETCH)

    # What's on the pins?
    box = cat(hi, lo)
    stacked <= cat(lit(1, width: 8), s)
    vector = mux(booting, lit(0xfffc, width: 16),
             mux(by_nmi, lit(0xfffa, width: 16), lit(0xfffe, width: 16)))
    addr <= case_select(state, {
      READ => box, WRITE => box,
      INDEX => box, GUESS => box,
      CHANGE => box, BACK => box,
      POINT_LO => box, POINT_HI => box,
      JUMP_LO => box, JUMP_HI => box,
      PUSH_A => stacked, PUSH_P => stacked,
      PULL => stacked, PULL_A => stacked, PULL_P => stacked,
      PEEK => stacked, PUSH_HI => stacked, PUSH_LO => stacked,
      PULL_LO => stacked, PULL_HI => stacked,
      VECTOR_LO => vector, VECTOR_HI => vector + 1
    }, default: pc)
    writing <= (state == WRITE) | (state == CHANGE) | (state == BACK) |
               (state == PUSH_A) | (state == PUSH_P) |
               (state == PUSH_HI) | (state == PUSH_LO)
    rw <= ~writing
    register = case_select(code[1..0], {1 => a, 2 => x}, default: y)
    data_out <= case_select(state, {
      WRITE => register, CHANGE => data, BACK => result,
      PUSH_P => cat(n, v, lit(1, width: 1), ~forced, d, i, z, c),
      PUSH_HI => pc[15..8], PUSH_LO => pc[7..0]
    }, default: a)
    go <= enable & (ready | writing)
    sync <= (state == FETCH)

    a_out <= a
    x_out <= x
    y_out <= y
    s_out <= s
    p_out <= cat(n, v, lit(2, width: 2), d, i, z, c)
    pc_out <= pc
    state_out <= state
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    state: VECTOR_LO, pc: 0, code: 0xea, data: 0, a: 0, x: 0, y: 0, s: 0xfd,
    lo: 0, hi: 0,
    crossed: 0,
    booting: 1,
    forced: 0, irq_seen: 0, ask: 0,
    nmi_seen: 1, nmi_before: 1, nmi_waiting: 0, by_nmi: 0,
    n: 0, v: 0, d: 0, i: 1, z: 0, c: 0
  } do
    fetching = state == FETCH

    # Interrupts
    irq_seen <= mux(go, ~irq_n, irq_seen)
    nmi_seen <= mux(go, nmi_n, nmi_seen)
    nmi_before <= mux(go, nmi_seen, nmi_before)
    falls = nmi_before & ~nmi_seen
    served = (state == VECTOR_LO) & by_nmi
    nmi_waiting <= mux(go, (nmi_waiting | falls) & ~served, nmi_waiting)
    by_nmi <= mux(go, mux(fetching, nmi_waiting, by_nmi), by_nmi)
    ask <= mux(go, (irq_seen & ~i) | nmi_waiting | falls, ask)
    forced <= mux(go, mux(fetching, ask, forced), forced)
    booting <= mux(go, booting & (state != VECTOR_HI), booting)

    # Where we are
    state <= mux(go, next_state, state)
    arriving = mux(ask, lit(0, width: 8), data_in)
    code <= mux(go, mux(fetching, arriving, code), code)
    leaves = (state == THIRD) & ((code == 0x4c) | calls)
    second = (state == SECOND) & ~single & ~returns & ~resumes & ~forced
    onwards = (fetching & ~ask) | second |
              ((state == THIRD) & ~leaves) | (state == SKIP)
    page = pc[15..8]
    right_page = mux(lo[7], (page - 1)[7..0], (page + 1)[7..0])
    pc <= mux(go, case_select(state, {
      THIRD => mux(leaves, cat(data_in, lo), pc + 1),
      HOP => cat(page, hop[7..0]),
      FIX => cat(right_page, pc[7..0]),
      JUMP_HI => cat(data_in, data),
      PULL_HI => cat(data_in, data),
      VECTOR_HI => cat(data_in, data)
    }, default: mux(onwards, pc + 1, pc)), pc)

    # The address we're working out
    lo <= mux(go, case_select(state, {
      SECOND => data_in,
      THIRD => mux(way == ABSOLUTE_I, near[7..0], lo),
      INDEX => near[7..0],
      POINT_LO => lo + 1, JUMP_LO => lo + 1,
      POINT_HI => mux(way == POINT_Y, near[7..0], data)
    }, default: lo), lo)
    hi <= mux(go, case_select(state, {
      SECOND => lit(0, width: 8), THIRD => data_in,
      GUESS => hi + crossed,
      POINT_HI => data_in
    }, default: hi), hi)
    crossed <= mux(go, near[8], crossed)

    # The number, and what's done with it. The answer is written
    # while the next instruction is being fetched.
    data <= mux(go, mux(fetching | writing, data, data_in), data)
    a <= mux(go, mux(fetching & to_a, result, a), a)
    x <= mux(go, mux(fetching & to_x, result, x), x)
    y <= mux(go, mux(fetching & to_y, result, y), y)
    up = (state == PULL) | (state == PULL_LO) |
         ((state == PULL_P) & resumes)
    down = (state == PUSH_A) | (state == PUSH_P) |
           (state == PUSH_HI) | (state == PUSH_LO)
    s <= mux(go, mux(fetching & to_s, x, mux(up, s + 1, mux(down, s - 1, s))), s)

    # The flags
    flag_op = fetching & (code[4..0] == 0x18) & (code != 0x98)
    whole = state == PULL_P
    n <= mux(go, mux(whole, data_in[7], mux(fetching & sets_nz, alu_n, n)), n)
    z <= mux(go, mux(whole, data_in[1], mux(fetching & sets_nz, alu_z, z)), z)
    c <= mux(go, mux(whole, data_in[0],
            mux(flag_op & (code[7..6] == 0), code[5],
            mux(fetching & sets_c, alu_c, c))), c)
    v <= mux(go, mux(whole, data_in[6],
            mux(flag_op & (code == 0xb8), 0,
            mux(fetching & sets_v, alu_v, v))), v)
    i <= mux(go, mux(whole, data_in[2],
            mux(state == VECTOR_LO, 1,
            mux(flag_op & (code[7..6] == 1), code[5], i))), i)
    d <= mux(go, mux(whole, data_in[3],
            mux(flag_op & (code[7..6] == 3), code[5], d)), d)
  end
end
