require_relative '02_pins'

class BlockChannel < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :reset
  input :ce
  input :wr
  input :addr, width: 4
  input :din, width: 8
  input :lcd_mode, width: 2
  output :source, width: 16
  output :target, width: 16
  output :request
  output :store
  output :status, width: 8
  wire :high_s, width: 8
  wire :low_s, width: 4
  wire :high_d, width: 5
  wire :low_d, width: 4
  wire :offset, width: 11
  wire :left, width: 7
  wire :running
  wire :windowed
  wire :used
  wire :pending
  wire :begin_copy
  wire :cancel
  wire :end_block

  behavior do
    command = ce & wr & (addr == lit(5, width: 4))
    begin_copy <= command & ~running
    cancel <= command & running & windowed & ~din[7]
    blank = lcd_mode == lit(0, width: 2)
    permit = ~windowed | (blank & ~used)
    slot = ~reset & running & ce & permit & ~cancel
    request <= slot & ~pending
    store <= slot & pending
    end_block <= store & (offset[3..0] == lit(15, width: 4))
    delta = cat(lit(0, width: 5), offset)
    source <= cat(high_s, low_s, lit(0, width: 4)) + delta
    base = cat(lit(4, width: 3), high_d, low_d, lit(0, width: 4))
    target <= base + delta
    status <= cat(~running, left)
  end

  sequential clock: :clk, reset: :reset, reset_values: {
    high_s: 0, low_s: 0, high_d: 0, low_d: 0, left: 127, offset: 0,
    running: 0, windowed: 0, used: 0, pending: 0
  } do
    edit = ce & wr & ~running
    high_s <= mux(edit & (addr == lit(1, width: 4)), din, high_s)
    low_s <= mux(edit & (addr == lit(2, width: 4)), din[7..4], low_s)
    high_d <= mux(edit & (addr == lit(3, width: 4)), din[4..0], high_d)
    low_d <= mux(edit & (addr == lit(4, width: 4)), din[7..4], low_d)
    done = end_block & (left == lit(0, width: 7))
    running <= begin_copy | (running & ~(cancel | done))
    windowed <= mux(begin_copy, din[7], windowed)
    left <= mux(begin_copy, din[6..0],
                mux(end_block, left - lit(1, width: 7), left))
    offset <= mux(begin_copy, lit(0, width: 11),
                  mux(store, offset + lit(1, width: 11), offset))
    pending <= request | (pending & ~store & ~cancel)
    outside = lcd_mode != lit(0, width: 2)
    used <= (used | end_block) & ~outside & ~begin_copy
  end
end

def registers(unit, command)
  [0xc1, 0x23, 0x04, 0x56, command].each_with_index do |b, i|
    edge(unit, wr: 1, ce: 1, addr: i + 1, din: b, lcd_mode: 3)
  end
  drive(unit, wr: 0)
end

if __FILE__ == $PROGRAM_NAME
  c = wire_up(BlockChannel, reset: 1)
  edge(c)
  drive(c, reset: 0)
  registers(c, 0x81)
  drive(c, lcd_mode: 0)
  raise unless read(c, :source, :target, :request) == [0xc120, 0x8450, 1]
  edge(c)
  raise unless read(c, :source, :target, :store) == [0xc120, 0x8450, 1]
  edge(c)
  raise unless read(c, :source, :target, :request) == [0xc121, 0x8451, 1]
  puts 'C120 to 8450, advance after the store'
end
