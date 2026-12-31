require_relative '33_core'
require_relative '20_cache'
require_relative '18_arbiter'
require_relative '29_tlb'
require_relative '29_walker'

# The core with its caches, and with two ways out: one to the large
# memory, by the line, and one to the devices, by the word.
class Processor < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  input :clk
  input :rst
  input :start, width: 32
  input :time, width: 64
  input :timer_irq
  input :device_irq, width: 2
  # The large memory: 16 words at a time
  output :ask
  output :write
  output :at, width: 30
  output :to_mem, width: 32
  input :from_mem, width: 32
  input :beat
  input :over
  # The devices
  output :dev_want
  output :dev_store
  output :dev_at, width: 32
  output :dev_out, width: 32
  input :dev_in, width: 32
  # Somebody else who wants to get at the memory. It goes through the
  # cache, so it always finds the newest values.
  input :disk_want
  input :disk_store
  input :disk_at, width: 32
  input :disk_mask, width: 4
  input :disk_out, width: 32
  output :disk_in, width: 32
  output :disk_ok
  # For looking on
  LOOKS = {done: 1, done_pc: 32, done_rd: 5, done_value: 32, trapped: 1}
  LOOKS.each { |pin, width| output pin, width: width }

  CORE = {
    i_look: 32, i_addr: 32, i_word: 32, i_ok: 1,
    d_look: 32, d_want: 1, d_addr: 32, d_store: 1, d_mask: 4, d_out: 32, d_word: 32, d_ok: 1,
    clean: 1, cleaned: 1, forget: 1,
    i_nothing: 1, d_nothing: 1,
    mode: 2,
    i_fault: 1, d_changes: 1, d_fault: 1, data_mode: 2, satp: 32, sum: 1, mxr: 1, forget_pages: 1
  }
  wires CORE
  OUTSIDE = %i[time timer_irq device_irq]
  connect :core, Core, [:clk, :rst, :start, *OUTSIDE, *CORE.keys, *LOOKS.keys].to_h { |pin| [pin, pin] }

  # ---- From addresses to real addresses
  wires i_known: 1, i_frame: 20, i_rights: 8, d_known: 1, d_frame: 20, d_rights: 8
  wires i_page: 20, d_page: 20, i_lost: 1, d_lost: 1, root: 20, restart: 1
  wires learn_i: 1, learn_d: 1, page: 20, frame: 20, rights: 8
  %w[i d].each do |side|
    connect :"#{side}_tlb", Tlb,
            clk: :clk, rst: :rst, page: :"#{side}_page", known: :"#{side}_known",
            frame: :"#{side}_frame", rights: :"#{side}_rights", learn: :"learn_#{side}",
            new_page: :page, new_frame: :frame, new_rights: :rights, forget: :forget_pages
  end
  wires walk_want: 1, walk_at: 32, walk_store: 1, walk_out: 32, walk_ok: 1
  connect :walker, Walker,
          clk: :clk, rst: :restart, root: :root, i_lost: :i_lost, i_page: :i_page,
          d_lost: :d_lost, d_page: :d_page, d_changes: :d_changes,
          want: :walk_want, at: :walk_at, store: :walk_store, to_cache: :walk_out,
          from_cache: :c_word, ok: :walk_ok,
          learn_i: :learn_i, learn_d: :learn_d, page: :page, frame: :frame, rights: :rights

  # ---- The two caches, and who gets the memory
  wires yes: 1, no: 1, no_mask: 4, nothing: 32
  wires i_near: 12, i_want: 1, i_real: 32, i_ask: 1, i_write: 1, i_at: 30, i_to_mem: 32,
        i_beat: 1, i_cleaned: 1, i_turn: 1
  connect :i_cache, Cache,
          clk: :clk, rst: :rst, look: :i_near, want: :i_want, addr: :i_real, word: :i_word, ok: :i_ok,
          store: :no, mask: :no_mask, din: :nothing, forget: :forget, clean: :no, cleaned: :i_cleaned,
          ask: :i_ask, write: :i_write, at: :i_at, to_mem: :i_to_mem,
          from_mem: :from_mem, beat: :i_beat, over: :over
  wires d_near: 12, c_want: 1, c_addr: 32, c_store: 1, c_mask: 4, c_in: 32, c_word: 32, c_ok: 1,
        d_ask: 1, d_write: 1, d_at: 30, d_beat: 1, d_turn: 1, d_real: 32, d_cached: 1
  connect :d_cache, Cache,
          clk: :clk, rst: :rst, look: :d_near, want: :c_want, addr: :c_addr, word: :c_word, ok: :c_ok,
          store: :c_store, mask: :c_mask, din: :c_in, forget: :no, clean: :clean, cleaned: :cleaned,
          ask: :d_ask, write: :d_write, at: :d_at, to_mem: :to_mem,
          from_mem: :from_mem, beat: :d_beat, over: :over
  connect :arbiter, Arbiter, clk: :clk, rst: :rst, i_ask: :i_ask, d_ask: :d_ask,
                             i_turn: :i_turn, d_turn: :d_turn, over: :over

  behavior do
    yes <= lit(1, width: 1)
    no <= lit(0, width: 1)
    no_mask <= lit(0, width: 4)
    nothing <= lit(0, width: 32)
    i_near <= i_look[11..0]
    d_near <= d_look[11..0]

    # ---- Instructions. Are there pages, and do we know this one?
    root <= satp[19..0]
    restart <= rst | forget_pages
    i_paged = local(:i_paged, satp[31] & (mode != 3), width: 1)
    i_page <= i_addr[31..12]
    i_real <= mux(i_paged, cat(i_frame, i_addr[11..0]), i_addr)
    i_lost <= i_paged & ~i_known
    # The user's pages are for the user only, and the others for S.
    i_fault <= i_paged & i_known & ~(i_rights[3] & (i_rights[4] == (mode == 0)))
    i_nothing <= ~i_lost & ~i_fault & (i_real[31..27] != 0b10000)
    i_want <= ~i_lost & ~i_fault & ~i_nothing

    # ---- Numbers
    d_paged = local(:d_paged, satp[31] & (data_mode != 3), width: 1)
    d_page <= d_addr[31..12]
    d_real <= mux(d_paged, cat(d_frame, d_addr[11..0]), d_addr)
    owner = mux(data_mode == 0, d_rights[4], ~d_rights[4] | sum)
    allowed = owner & mux(d_changes, d_rights[2], d_rights[1] | (mxr & d_rights[3]))
    # The first store into a page has to leave its mark in the table.
    unmarked = d_changes & d_rights[2] & ~d_rights[7]
    d_lost <= d_want & d_paged & (~d_known | unmarked)
    d_fault <= d_paged & d_known & ~allowed
    fine = local(:fine, d_want & ~d_lost & ~d_fault, width: 1)
    d_cached <= fine & (d_real[31..27] == 0b10000)
    device = local(:device, fine & (d_real[31..29] == 0), width: 1)
    d_nothing <= fine & ~d_cached & ~device
    dev_want <= device
    dev_store <= d_store
    dev_at <= d_real
    dev_out <= d_out
    d_word <= mux(device, dev_in, c_word)
    # The core comes first, then the walker, and then the disk.
    c_want <= d_cached | walk_want | disk_want
    c_addr <= mux(d_cached, d_real, mux(walk_want, walk_at, disk_at))
    c_store <= mux(d_cached, d_store, mux(walk_want, walk_store, disk_store))
    c_mask <= mux(d_cached, d_mask, mux(walk_want, lit(15, width: 4), disk_mask))
    c_in <= mux(d_cached, d_out, mux(walk_want, walk_out, disk_out))
    walk_ok <= ~d_cached & walk_want & c_ok
    disk_ok <= ~d_cached & ~walk_want & c_ok
    disk_in <= c_word
    d_ok <= device | (d_cached & c_ok)

    # ---- One memory for both caches
    ask <= mux(d_turn, d_ask, i_turn & i_ask)
    write <= d_turn & d_write
    at <= mux(d_turn, d_at, i_at)
    i_beat <= beat & i_turn
    d_beat <= beat & d_turn
  end
end
