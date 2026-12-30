require_relative '12_cpu'

class Store < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 65_536, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  async_read :dout, from: :bytes, addr: :addr

  # For the testbench: fill the memory before the machine starts.
  def install(image)
    image.each_with_index { |byte, i| mem_write(:bytes, i, byte, 8) }
  end

  def box(address)
    mem_read(:bytes, address)
  end
end

class Screen < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :address, width: 16
  input :writing
  input :byte, width: 8
  output :fresh
  output :place, width: 11
  output :letter, width: 8
  wire :mine

  behavior do
    inside = (address >= lit(0x0800, width: 16)) &
             (address < lit(0x0f80, width: 16))
    mine <= writing & inside
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {fresh: 0, place: 0, letter: 0} do
    fresh <= mine
    place <= mux(mine, address[10..0], place)
    letter <= mux(mine, byte, letter)
  end
end

class Board < CIRCT::Component
  input :clk
  input :rst
  output :halted
  output :fresh
  output :place, width: 11
  output :letter, width: 8
  wire :address, width: 16
  wire :to_memory, width: 8
  wire :from_memory, width: 8
  wire :writing

  instance :cpu, CPU
  instance :store, Store
  instance :screen, Screen
  port :clk => [[:cpu, :clk], [:store, :clk], [:screen, :clk]]
  port :rst => [[:cpu, :rst], [:screen, :rst]]
  port [:cpu, :mem_addr] => :address
  port [:cpu, :mem_data_out] => :to_memory
  port [:cpu, :mem_write_en] => :writing
  port :address => [[:store, :addr], [:screen, :address]]
  port :to_memory => [[:store, :din], [:screen, :byte]]
  port :writing => [[:store, :we], [:screen, :writing]]
  port [:store, :dout] => :from_memory
  port :from_memory => [:cpu, :mem_data_in]
  port [:cpu, :halted] => :halted
  port [:screen, :fresh] => :fresh
  port [:screen, :place] => :place
  port [:screen, :letter] => :letter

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

# Run until it stops. Give back the screen and the number of cycles.
def play(board, limit: 2000)
  rows = Array.new(24) { ' ' * 80 }
  limit.times do |cycle|
    fresh, place, letter, halted =
      read(board, :fresh, :place, :letter, :halted)
    rows[place / 80][place % 80] = letter.chr if fresh == 1
    return [rows, cycle] if halted == 1

    edge(board)
  end
  raise "still running after #{limit} cycles"
end

if $PROGRAM_NAME == __FILE__
  screen = Screen.new
  edge(screen, rst: 1, address: 0, writing: 0, byte: 0)
  drive(screen, rst: 0)
  [0x07ff, 0x0800, 0x0851, 0x0f7f, 0x0f80].each do |address|
    edge(screen, address: address, writing: 1, byte: 'A'.ord)
    puts format('%04X %d %d', address, *read(screen, :fresh, :place))
  end
  edge(screen, address: 0x0800, writing: 0)
  check(screen, fresh: 0)
end
