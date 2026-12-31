require_relative '19_core'
require_relative '18_dram'
require_relative '18_arbiter'
require_relative '19_cache'
require_relative '10_table'

# 64K words, in four rows of bytes, as in Chapter 7. These are the chips.
ram :ChipLane, 65_536, 8, readers: 2

# A processor with a memory that takes its time
class Board < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  extend FastPins
  fast_pins
  input :clk
  input :rst
  input :start, width: 32
  input :spy, width: 32
  output :spied, width: 32
  input :read_at, width: 14
  output :letter, width: 8
  output :written, width: 14
  output :stopped
  output :count, width: 32
  LOOKS = {done: 1, done_pc: 32, done_rd: 5, done_value: 32}
  LOOKS.each { |pin, width| output pin, width: width }

  CORE = {
    i_look: 32,
    i_addr: 32, i_word: 32, i_ok: 1,
    d_want: 1, d_addr: 32, d_store: 1, d_mask: 4, d_out: 32, d_word: 32, d_ok: 1
  }
  wires CORE
  connect :cpu, Core, [:clk, :rst, :start, *CORE.keys, *LOOKS.keys].to_h { |pin| [pin, pin] }

  # Whose turn is it?
  wires i_ask: 1, d_ask: 1, i_turn: 1, d_turn: 1, beat: 1, over: 1, i_beat: 1, d_beat: 1
  connect :arbiter, Arbiter, clk: :clk, rst: :rst, i_ask: :i_ask, d_ask: :d_ask,
                             i_turn: :i_turn, d_turn: :d_turn, over: :over
  wires ask: 1, write: 1, at: 30, last: 4, mask: 4, to_mem: 32, from_mem: 32, chip_at: 30, chip_write: 1
  connect :dram, Dram, clk: :clk, rst: :rst, ask: :ask, write: :write, at: :at, last: :last,
                       beat: :beat, over: :over, chip_at: :chip_at, chip_write: :chip_write
  wires place: 16, spy_place: 16
  4.times do |i|
    wires "we#{i}": 1, "in#{i}": 8, "out#{i}": 8, "s#{i}": 8
    connect :"lane#{i}", ChipLane, clk: :clk, we: :"we#{i}", to: :place, din: :"in#{i}",
                                   from: :place, dout: :"out#{i}", from2: :spy_place, dout2: :"s#{i}"
  end
  wires types: 1, d_letter: 8
  connect :paper, Paper, clk: :clk, we: :types, to: :written, din: :d_letter,
                         from: :read_at, dout: :letter
  wires in_memory: 1, i_at: 30, loads: 1
  connect :i_cache, ReadCache, clk: :clk, rst: :rst, look: :i_look, addr: :i_addr, word: :i_word, ok: :i_ok,
                               ask: :i_ask, at: :i_at, from_mem: :from_mem, beat: :i_beat, over: :over

  behavior do
    device = d_want & ((d_addr == 0x10000000) | (d_addr == 0x100000))
    in_memory <= d_want & ~device
    types <= device & d_store & d_addr[28]
    d_letter <= d_out[7..0]
    # Instructions come by the line, numbers still one by one.
    d_ask <= in_memory
    ask <= (i_turn & i_ask) | d_turn
    write <= d_turn & d_store
    at <= mux(d_turn, d_addr[31..2], i_at)
    last <= mux(d_turn, lit(0, width: 4), lit(15, width: 4))
    mask <= d_mask
    to_mem <= d_out
    d_word <= from_mem
    i_beat <= beat & i_turn
    d_beat <= beat & d_turn
    d_ok <= device | d_beat
    # The chips
    place <= chip_at[15..0]
    spy_place <= spy[17..2]
    from_mem <= cat(out3, out2, out1, out0)
    spied <= cat(s3, s2, s1, s0)
    4.times do |i|
      send(:"we#{i}") <= chip_write & mask[i]
      send(:"in#{i}") <= to_mem[i * 8 + 7..i * 8]
    end
  end
  sequential clock: :clk, reset: :rst, reset_values: {written: 0, stopped: 0, count: 0} do
    written <= written + types
    stopped <= stopped | (d_want & d_store & (d_addr == 0x100000))
    count <= count + done
  end
end

