require_relative '10_plan_rom'

# The plans that have been written so far
plan_rom(:Plans, PLANS)

class SM83 < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :enable
  input :irq
  input :vector, width: 3
  input :wake
  input :data_in, width: 8
  output :addr_out, width: 16
  output :data_out, width: 8
  output :rd
  output :wr
  output :sync
  output :served
  output :stopped
  output :regs, width: 64
  output :sp_out, width: 16
  output :pc_out, width: 16

  # What the programmer sees
  %i[a b c d e h l].each { |name| wire name, width: 8 }
  %i[fz fn fh fc].each { |name| wire name }
  wire :sp, width: 16
  wire :pc, width: 16

  # What only we see
  wire :code, width: 8
  wire :second
  wire :step, width: 3
  wire :z, width: 8
  wire :w, width: 8
  wire :ime
  wire :forced

  # The plan for this cycle
  instance :plans, Plans
  wire :place, width: 12
  port :place => [:plans, :place]
  WIDTHS.each do |column, width|
    wire column, width: width
    port [:plans, column] => column
  end

  instance :alu, Alu
  wire :alu_a, width: 8
  wire :alu_b, width: 8
  wire :alu_which, width: 3
  wire :result, width: 8
  port :alu_a => [:alu, :left]
  port :alu_b => [:alu, :right]
  port :alu_which => [:alu, :which]
  port :op => [:alu, :op]
  port [:alu, :result] => :result
  %i[z n h c].each do |flag|
    wire :"new_#{flag}"
    port [:alu, flag] => :"new_#{flag}"
    port :"f#{flag}" => [:alu, :"#{flag}_in"]
  end

  wire :addr, width: 16
  wire :beyond, width: 16
  wire :pair_now, width: 16
  wire :hopped, width: 16
  wire :fetching
  wire :ask
  wire :is_true
  wire :stays

  behavior do
    place <= cat(second, code, step)

    # Which registers does the code mean?
    pair_hi = local(:pair_hi, case_select(code[5..4], {
      0 => b, 1 => d, 2 => h
    }, default: mux(code[7], a, sp[15..8])), width: 8)
    pair_lo = local(:pair_lo, case_select(code[5..4], {
      0 => c, 1 => e, 2 => l
    }, default: mux(code[7], cat(fz, fn, fh, fc, lit(0, width: 4)),
                    sp[7..0])), width: 8)
    pair_now <= cat(pair_hi, pair_lo)
    all = {0 => b, 1 => c, 2 => d, 3 => e, 4 => h, 5 => l, 7 => a}
    reg_z = case_select(code[2..0], all, default: z)
    reg_y = case_select(code[5..3], all, default: z)

    # The address, and the one beside it
    addr <= case_select(where, {
      number(:where, :hl) => cat(h, l),
      number(:where, :pair) => pair_now,
      number(:where, :sp) => sp,
      number(:where, :wz) => cat(w, z),
      number(:where, :page_n) => cat(lit(0xff, width: 8), z),
      number(:where, :page_c) => cat(lit(0xff, width: 8), c)
    }, default: pc)
    going_up = move == number(:move, :up)
    going_down = local(:going_down, move == number(:move, :down), width: 1)
    beyond <= mux(going_up & ~ask, addr + 1,
              mux(going_down, addr - 1, addr))

    # The ALU
    alu_a <= case_select(left, {
      number(:left, :h) => h, number(:left, :l) => l,
      number(:left, :sp_lo) => sp[7..0]
    }, default: a)
    alu_b <= case_select(right, {
      number(:right, :reg_z) => reg_z, number(:right, :reg_y) => reg_y,
      number(:right, :a) => a,
      number(:right, :pair_lo) => pair_lo, number(:right, :pair_hi) => pair_hi,
      number(:right, :pc_lo) => pc[7..0], number(:right, :pc_hi) => pc[15..8],
      number(:right, :sp_lo) => sp[7..0], number(:right, :sp_hi) => sp[15..8]
    }, default: z)
    alu_which <= code[5..3]
    base = mux(whole == number(:whole, :hop_sp), sp, pc)
    hopped <= base + cat(z[7].replicate(8), z)

    # Conditions, and who interrupts
    flag = mux(code[4], fc, fz)
    is_true <= (flag == code[3])
    fetching <= (into == number(:into, :code))
    ask <= fetching & ime & irq & (extra != number(:extra, :disable)) &
           (extra != number(:extra, :prefix))
    asleep = local(:asleep, (extra == number(:extra, :sleep)) & ~irq, width: 1)
    halted = local(:halted, (extra == number(:extra, :stop)) & ~wake, width: 1)
    stays <= asleep | halted
    stopped <= halted

    addr_out <= addr
    data_out <= result
    rd <= (bus == number(:bus, :read))
    wr <= (bus == number(:bus, :write))
    sync <= fetching & (extra != number(:extra, :prefix))
    served <= forced & (whole == number(:whole, :fixed)) & enable
    regs <= cat(a, fz, fn, fh, fc, lit(0, width: 4), b, c, d, e, h, l)
    sp_out <= sp
    pc_out <= pc
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    a: 0, b: 0, c: 0, d: 0, e: 0, h: 0, l: 0, fz: 0, fn: 0, fh: 0, fc: 0,
    sp: 0, pc: 0, code: 0, second: 0, step: 0, z: 0, w: 0, ime: 0, forced: 0
  } do
    # Which step is next?
    ends = (test == 1) & ~is_true
    after = mux(fetching, lit(0, width: 3),
            mux(ends, lit(7, width: 3), mux(stays, step, step + 1)))
    step <= mux(enable, after, step)
    # D3 from a program is as good as DB: neither of them exists.
    # (Behind CB, though, it's an instruction like any other.)
    unused = (data_in == 0xd3) & (extra != number(:extra, :prefix))
    arriving = mux(unused, lit(0xdb, width: 8), data_in)
    code <= mux(enable & fetching, mux(ask, lit(0xd3, width: 8), arriving), code)
    second <= mux(enable & fetching, extra == number(:extra, :prefix), second)
    forced <= mux(enable & fetching, ask, forced)
    ime <= mux(enable, mux(forced & (step == 0), lit(0, width: 1),
           case_select(extra, {
             number(:extra, :enable) => lit(1, width: 1),
             number(:extra, :enable_now) => lit(1, width: 1),
             number(:extra, :disable) => lit(0, width: 1)
           }, default: ime)), ime)

    # Bytes that arrive, and answers of the ALU
    z <= mux(enable, mux(into == number(:into, :z), data_in,
         mux(whole == number(:whole, :hop), hopped[7..0],
         mux(whole == number(:whole, :hop_sp), hopped[7..0],
         mux(save == number(:save, :wz), beyond[7..0], z)))), z)
    w <= mux(enable, mux(into == number(:into, :w), data_in,
         mux(whole == number(:whole, :hop), hopped[15..8],
         mux(whole == number(:whole, :hop_sp), hopped[15..8],
         mux(save == number(:save, :wz), beyond[15..8], w)))), w)

    # Registers of a byte. An answer goes to one of them, a pair to two.
    goal = case_select(to, {
      number(:to, :a) => lit(7, width: 4), number(:to, :l) => lit(5, width: 4),
      number(:to, :h) => lit(4, width: 4),
      number(:to, :reg_y) => cat(lit(0, width: 1), code[5..3]),
      number(:to, :reg_z) => cat(lit(0, width: 1), code[2..0])
    }, default: lit(8, width: 4))
    here = save == number(:save, :pair)
    loads = whole == number(:whole, :pair)
    writes = here | loads
    pair_in = mux(loads, cat(w, z), beyond)
    p = code[5..4]
    hl = (writes & (p == 2)) | (save == number(:save, :hl)) |
         (whole == number(:whole, :hl))
    hl_in = mux(writes, pair_in,
            mux(whole == number(:whole, :hl), cat(w, z), beyond))
    b <= mux(enable, mux(writes & (p == 0), pair_in[15..8],
         mux(goal == 0, result, b)), b)
    c <= mux(enable, mux(writes & (p == 0), pair_in[7..0],
         mux(goal == 1, result, c)), c)
    d <= mux(enable, mux(writes & (p == 1), pair_in[15..8],
         mux(goal == 2, result, d)), d)
    e <= mux(enable, mux(writes & (p == 1), pair_in[7..0],
         mux(goal == 3, result, e)), e)
    h <= mux(enable, mux(hl, hl_in[15..8], mux(goal == 4, result, h)), h)
    l <= mux(enable, mux(hl, hl_in[7..0], mux(goal == 5, result, l)), l)
    pops_af = loads & (p == 3) & code[7]
    a <= mux(enable, mux(pops_af, w, mux(goal == 7, result, a)), a)

    # The flags
    fz <= mux(enable, mux(pops_af, z[7],
          mux(flags[3], new_z & (z_is_0 == 0), fz)), fz)
    fn <= mux(enable, mux(pops_af, z[6], mux(flags[2], new_n, fn)), fn)
    fh <= mux(enable, mux(pops_af, z[5], mux(flags[1], new_h, fh)), fh)
    fc <= mux(enable, mux(pops_af, z[4], mux(flags[0], new_c, fc)), fc)

    # SP and PC
    sp <= mux(enable, mux(writes & (p == 3) & ~code[7], pair_in,
          mux(save == number(:save, :sp), beyond,
          mux(whole == number(:whole, :sp), cat(w, z), sp))), sp)
    start = mux(forced, cat(lit(1, width: 5), vector), cat(lit(0, width: 5), code[5..3]))
    pc <= mux(enable, mux(whole == number(:whole, :pc), cat(w, z),
          mux(whole == number(:whole, :fixed),
              cat(lit(0, width: 5), start, lit(0, width: 3)),
          mux(save == number(:save, :pc), beyond, pc))), pc)
  end
end
