require_relative '34_processor'
require_relative '18_dram'
require_relative '10_fast'
require_relative '22_serial'
require_relative '22_terminal'
require_relative '25_timer'
require_relative '31_plic'
require_relative '34_disk'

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
  # The terminal
  input :typed, width: 12
  input :read_at, width: 16
  output :letter, width: 8
  output :written, width: 16
  output :stopped
  output :count, width: 32
  LOOKS = {done: 1, done_pc: 32, done_rd: 5, done_value: 32, trapped: 1}
  LOOKS.each { |pin, width| output pin, width: width }

  OUT = {ask: 1, write: 1, at: 30, to_mem: 32, from_mem: 32, beat: 1, over: 1,
         dev_want: 1, dev_store: 1, dev_at: 32, dev_out: 32, dev_in: 32}
  wires OUT
  CALLS = {time: 64, timer_irq: 1, device_irq: 2}
  wires CALLS
  DISK = {disk_want: 1, disk_store: 1, disk_at: 32, disk_mask: 4, disk_out: 32, disk_in: 32, disk_ok: 1}
  wires DISK
  connect :processor, Processor, [:clk, :rst, :start, *CALLS.keys, *OUT.keys, *DISK.keys, *LOOKS.keys]
    .to_h { |pin| [pin, pin] }

  wires chip_at: 30, chip_write: 1, last: 4
  connect :dram, Dram, clk: :clk, rst: :rst, ask: :ask, write: :write, at: :at, last: :last,
                       beat: :beat, over: :over, chip_at: :chip_at, chip_write: :chip_write

  # ---- The devices
  wires letter_out: 8
  wires serial_at: 3, serial_we: 1, serial_re: 1, serial_word: 8, serial_irq: 1, to_terminal: 1, from_terminal: 1
  connect :serial, Serial, clk: :clk, rst: :rst, we: :serial_we, re: :serial_re, at: :serial_at,
                           din: :letter_out, dout: :serial_word, tx: :to_terminal, rx: :from_terminal,
                           irq: :serial_irq
  connect :terminal, Terminal, clk: :clk, rst: :rst, from_board: :to_terminal, to_board: :from_terminal,
                               typed: :typed, written: :written, read_at: :read_at, letter: :letter
  wires timer_at: 16, timer_we: 1, timer_word: 32
  connect :timer, Timer, clk: :clk, rst: :rst, we: :timer_we, at: :timer_at, din: :dev_out,
                         dout: :timer_word, time: :time, irq: :timer_irq
  wires plic_at: 24, plic_we: 1, plic_re: 1, plic_word: 32, disk_irq: 1
  connect :plic, Plic, clk: :clk, rst: :rst, we: :plic_we, re: :plic_re, at: :plic_at, din: :dev_out,
                       dout: :plic_word, disk: :disk_irq, serial: :serial_irq, irq: :device_irq
  wires port_at: 12, port_we: 1, port_word: 32
  connect :disk, Disk, clk: :clk, rst: :rst, we: :port_we, at: :port_at, din: :dev_out, dout: :port_word,
                       irq: :disk_irq, want: :disk_want, store: :disk_store, mem_at: :disk_at,
                       mask: :disk_mask, to_mem: :disk_out, from_mem: :disk_in, ok: :disk_ok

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
    is_serial = dev_want & (dev_at[31..12] == 0x10000)
    serial_at <= dev_at[2..0]
    serial_we <= is_serial & dev_store
    serial_re <= is_serial & ~dev_store
    is_timer = dev_want & (dev_at[31..16] == 0x0200)
    timer_at <= dev_at[15..0]
    timer_we <= is_timer & dev_store
    is_plic = dev_want & (dev_at[31..24] == 0x0c)
    plic_at <= dev_at[23..0]
    plic_we <= is_plic & dev_store
    plic_re <= is_plic & ~dev_store
    is_disk = dev_want & (dev_at[31..12] == 0x10001)
    port_at <= dev_at[11..0]
    port_we <= is_disk & dev_store
    dev_in <= mux(is_serial, serial_word.replicate(4), mux(is_timer, timer_word,
              mux(is_plic, plic_word, mux(is_disk, port_word, lit(0, width: 32)))))
  end

  sequential clock: :clk, reset: :rst, reset_values: {stopped: 0, count: 0} do
    stopped <= stopped | (dev_want & dev_store & (dev_at == 0x100000))
    count <= count + done
  end
end
