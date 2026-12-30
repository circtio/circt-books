require_relative '04_fetch'

class TilePort < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :addr, width: 16
  input :byte, width: 8
  input :mreq_n
  input :wr_n
  input :allow
  input :fetch, width: 13
  output :result, width: 8
  wire :local_addr, width: 13
  wire :write

  instance :vram, GB::DPRAM, addr_width: 13
  port :clk => [[:vram, :clock_a], [:vram, :clock_b]]
  port :local_addr => [:vram, :address_a]
  port :byte => [:vram, :data_a]
  port :write => [:vram, :wren_a]
  port :fetch => [:vram, :address_b]
  port [:vram, :q_b] => :result

  behavior do
    local_addr <= addr[12..0]
    region = addr[15..13] == lit(4, width: 3)
    write <= region & ~mreq_n & ~wr_n & allow
  end
end

cpu = processor
boot, = Diagnostic.images
store = wire_up(TilePort, allow: 1)
408.times do
  t_step(cpu, boot) do |address|
    data, req, wr = read(cpu, :data_out, :mreq_n, :wr_n)
    edge(store, addr: address, byte: data, mreq_n: req, wr_n: wr)
  end
end

edge(store, addr: 0x8000, byte: 0xff, mreq_n: 0, wr_n: 0, allow: 0)
edge(store, addr: 0xa000, allow: 1)
bytes = 17.times.map do |i|
  edge(store, fetch: i, wr_n: 1, mreq_n: 1)
  store.get_output(:result)
end
raise bytes.inspect unless bytes == [0x55] * 16 + [0]
puts 'Port B saw 16 pattern bytes followed by zero'
