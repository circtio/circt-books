require_relative '27_core'
require_relative '20_cache'
require_relative '18_arbiter'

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
  # For looking on
  LOOKS = {done: 1, done_pc: 32, done_rd: 5, done_value: 32, trapped: 1}
  LOOKS.each { |pin, width| output pin, width: width }

  CORE = {
    i_look: 32, i_addr: 32, i_word: 32, i_ok: 1,
    d_look: 32, d_want: 1, d_addr: 32, d_store: 1, d_mask: 4, d_out: 32, d_word: 32, d_ok: 1,
    clean: 1, cleaned: 1, forget: 1,
    i_nothing: 1, d_nothing: 1,
    mode: 2
  }
  wires CORE
  OUTSIDE = %i[time timer_irq device_irq]
  connect :core, Core, [:clk, :rst, :start, *OUTSIDE, *CORE.keys, *LOOKS.keys].to_h { |pin| [pin, pin] }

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

    # ---- Instructions. The memory begins at 80000000 and has 128 MB.
    i_real <= i_addr
    i_nothing <= (i_addr[31..27] != 0b10000)
    i_want <= ~i_nothing

    # ---- Numbers: from the memory, from a device, or from nowhere?
    d_real <= d_addr
    d_cached <= d_want & (d_addr[31..27] == 0b10000)
    device = local(:device, d_want & (d_addr[31..29] == 0), width: 1)
    d_nothing <= d_want & ~d_cached & ~device
    dev_want <= device
    dev_store <= d_store
    dev_at <= d_real
    dev_out <= d_out
    d_word <= mux(device, dev_in, c_word)
    c_want <= d_cached
    c_addr <= d_real
    c_store <= d_store
    c_mask <= d_mask
    c_in <= d_out
    d_ok <= device | c_ok

    # ---- One memory for both caches
    ask <= mux(d_turn, d_ask, i_turn & i_ask)
    write <= d_turn & d_write
    at <= mux(d_turn, d_at, i_at)
    i_beat <= beat & i_turn
    d_beat <= beat & d_turn
  end
end
