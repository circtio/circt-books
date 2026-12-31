require_relative '21_processor'
require_relative '18_dram'
require_relative '10_table'

# A computer on one board. The chips of the large memory are the 128 MB
# that the simulator brings with it, so we only drive their pins.
class Board < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  extend Connect
  extend FastPins
  fast_pins except: %i[data_addr data_we data_re data_wdata data_funct3]
  input :clk
  input :rst
  input :start, width: 32
  input :read_at, width: 14
  output :letter, width: 8
  output :written, width: 14
  output :stopped
  output :count, width: 32
  LOOKS = {done: 1, done_pc: 32, done_rd: 5, done_value: 32}
  LOOKS.each { |pin, width| output pin, width: width }

  OUT = {ask: 1, write: 1, at: 30, to_mem: 32, from_mem: 32, beat: 1, over: 1,
         dev_want: 1, dev_store: 1, dev_at: 32, dev_out: 32, dev_in: 32}
  wires OUT
  connect :processor, Processor, [:clk, :rst, :start, *OUT.keys, *LOOKS.keys].to_h { |pin| [pin, pin] }

  wires chip_at: 30, chip_write: 1, last: 4
  connect :dram, Dram, clk: :clk, rst: :rst, ask: :ask, write: :write, at: :at, last: :last,
                       beat: :beat, over: :over, chip_at: :chip_at, chip_write: :chip_write

  # ---- The devices
  wires letter_out: 8
  wires types: 1
  connect :paper, Paper, clk: :clk, we: :types, to: :written, din: :letter_out,
                         from: :read_at, dout: :letter

  behavior do
    last <= lit(15, width: 4)
    data_addr <= cat(chip_at, lit(0, width: 2))
    data_we <= chip_write
    data_re <= beat & ~write
    data_wdata <= to_mem
    data_funct3 <= lit(2, width: 3)
    from_mem <= data_rdata

    # Who's meant by this address?
    letter_out <= dev_out[7..0]
    types <= dev_want & dev_store & (dev_at == 0x10000000)
    dev_in <= lit(0, width: 32)
  end

  sequential clock: :clk, reset: :rst, reset_values: {stopped: 0, count: 0, written: 0} do
    stopped <= stopped | (dev_want & dev_store & (dev_at == 0x100000))
    count <= count + done
    written <= written + types
  end
end
