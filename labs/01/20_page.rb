require_relative '19_scanner'

class PageSum < CIRCT::Component
  input :clk
  input :rst
  input :go
  input :count, width: 9
  input :base, width: 8
  input :ready
  input :put
  input :slot, width: 8
  input :data, width: 8
  output :busy
  output :done
  output :bad_count
  output :remaining, width: 9
  output :take
  output :wrap
  output :total, width: 8
  output :address, width: 8
  output :word, width: 8
  output :write
  wire :running
  wire :request, width: 8
  wire :selected, width: 8
  wire :value, width: 8
  wire :we

  instance :ram, H::RAM
  instance :scan, Scanner
  port :clk => [[:ram, :clk], [:scan, :clk]]
  %i[rst go count base ready].each { |pin| port pin => [:scan, pin] }
  %i[done bad_count remaining take wrap total].each do |pin|
    port [:scan, pin] => pin
  end
  port [:scan, :busy] => :running
  port [:scan, :address] => :request
  port :we => [:ram, :we]
  port :selected => [:ram, :addr]
  port :data => [:ram, :din]
  port [:ram, :dout] => :value
  port :value => [:scan, :byte]

  behavior do
    selected <= mux(running, request, slot)
    we <= put & ~running & ~go & ~rst
    busy <= running
    address <= selected
    word <= value
    write <= we
  end
end

def clear_page_control(u)
  edge(u, rst: 1, go: 0, count: 0, base: 0, ready: 0, put: 0, slot: 0, data: 0)
  drive(u, rst: 0)
  check(u, busy: 0, done: 0, total: 0)
end

def fill(u, addr, bytes)
  bytes.each_with_index do |b, i|
    edge(u, put: 1, slot: (addr + i) % 256, data: b) { check(u, write: 1) }
    check(u, word: b)
  end
  drive(u, put: 0)
end

if $PROGRAM_NAME == __FILE__
  u = PageSum.new('page')
  clear_page_control(u)
  fill(u, 254, [0xf8, 0x19, 0x19])
  edge(u, go: 1, base: 254, count: 3, put: 1, slot: 0, data: 0xff) do
    check(u, write: 0, take: 0)
  end
  [1, 0, 1, 1].each do |ok|
    edge(u, go: 0, ready: ok, put: 1, slot: 0, data: 0xff) do
      check(u, write: 0)
      printf "%02X %02X %d ", *read(u, :address, :word, :take)
    end
    printf "%02X %d\n", *read(u, :total, :done)
  end
  check(u, write: 1, done: 1, total: 42, word: 0x19)
  drive(u, put: 0)
  edge(u, go: 1, count: 257, put: 1) do
    check(u, bad_count: 1, write: 0)
  end
  check(u, total: 42, busy: 0, done: 0, word: 0x19)
  edge(u, go: 1, put: 0, count: 0)
  check(u, total: 0, busy: 0, done: 1)
  edge(u)
  check(u, total: 0, busy: 0, done: 1)
  edge(u, go: 0)
  check(u, done: 0)
end
