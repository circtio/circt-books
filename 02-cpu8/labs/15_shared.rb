require_relative '14_board'
require_relative '../../01-digital-logic/labs/19_scanner'

class Mailbox < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :address, width: 16
  input :writing
  input :byte, width: 8
  input :busy
  input :total, width: 8
  output :page, width: 8
  output :base, width: 8
  output :count, width: 8
  output :go
  output :mine
  output :answer, width: 8

  behavior do
    mine <= (address >= lit(0x0f80, width: 16)) &
            (address < lit(0x0f88, width: 16))
    go <= writing & (address == lit(0x0f83, width: 16))
    answer <= mux(address[2..0] == 3, busy, total)
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {page: 0, base: 0, count: 0} do
    page <= mux(writing & (address == lit(0x0f80, width: 16)), byte, page)
    base <= mux(writing & (address == lit(0x0f81, width: 16)), byte, base)
    count <= mux(writing & (address == lit(0x0f82, width: 16)), byte, count)
  end
end

class SharedBoard < CIRCT::Component
  input :clk
  input :rst
  output :halted
  output :take
  wire :address, width: 16
  wire :to_memory, width: 8
  wire :from_memory, width: 8
  wire :to_cpu, width: 8
  wire :reading
  wire :writing
  wire :mine
  wire :answer, width: 8
  wire :page, width: 8
  wire :slot, width: 8
  wire :count, width: 8
  wire :wide_count, width: 9
  wire :using
  wire :free
  wire :store_address, width: 16
  wire :store_write

  instance :cpu, CPU
  instance :store, Store
  instance :mailbox, Mailbox
  instance :scanner, Scanner
  port :clk => [[:cpu, :clk], [:store, :clk], [:mailbox, :clk],
                [:scanner, :clk]]
  port :rst => [[:cpu, :rst], [:mailbox, :rst], [:scanner, :rst]]
  port [:cpu, :mem_addr] => :address
  port [:cpu, :mem_data_out] => :to_memory
  port [:cpu, :mem_read_en] => :reading
  port [:cpu, :mem_write_en] => :writing
  port [:cpu, :halted] => :halted
  port :to_cpu => [:cpu, :mem_data_in]
  port :address => [:mailbox, :address]
  port :writing => [:mailbox, :writing]
  port :to_memory => [[:mailbox, :byte], [:store, :din]]
  port [:mailbox, :mine] => :mine
  port [:mailbox, :answer] => :answer
  port [:mailbox, :page] => :page
  port [:mailbox, :base] => [:scanner, :base]
  port [:mailbox, :count] => :count
  port [:mailbox, :go] => [:scanner, :go]
  port :wide_count => [:scanner, :count]
  port [:scanner, :address] => :slot
  port [:scanner, :busy] => [:mailbox, :busy]
  port [:scanner, :total] => [:mailbox, :total]
  port [:scanner, :take] => :take
  port :free => [:scanner, :ready]
  port :from_memory => [:scanner, :byte]
  port :store_address => [:store, :addr]
  port :store_write => [:store, :we]
  port [:store, :dout] => :from_memory

  behavior do
    using <= (reading | writing) & ~mine
    free <= ~using
    store_address <= mux(using, address, cat(page, slot))
    store_write <= writing & ~mine
    to_cpu <= mux(mine, answer, from_memory)
    wide_count <= count
  end

  def install(image)
    cache_combinational_behavior!(static_expressions: true)
    @store.install(image)
    edge(self, rst: 1)
    drive(self, clk: 0)
    drive(self, rst: 0)
  end

  def box(address)
    @store.box(address)
  end
end
