require_relative '13_checksum'

class SerialSum < CIRCT::Component
  input :clk
  input :rst
  input :send_word
  input :data, width: 8
  input :ready
  output :shifting
  output :pending
  output :received, width: 8
  output :total, width: 8
  output :start
  output :take

  %i[zero one run full run_d full_d load terminal serial ack].each do |name|
    wire name
  end
  %i[unused initial_count packet].each { |name| wire name, width: 8 }

  instance :tx, H::ShiftRegister
  instance :rx, H::ShiftRegister
  instance :ticks, H::Counter
  instance :in_flight, H::Register, width: 1
  instance :waiting, H::Register, width: 1
  instance :sum, Checksum
  children = %i[tx rx ticks in_flight waiting sum]
  %i[clk rst].each { |pin| port pin => children.map { |u| [u, pin] } }
  port :zero => [[:tx, :dir], [:rx, :dir], [:ticks, :up], [:tx, :d_in],
                 [:rx, :load], [:sum, :clear]]
  port :one => [[:in_flight, :en], [:waiting, :en]]
  port :load => [[:tx, :load], [:ticks, :load]]
  port :run => [[:tx, :en], [:rx, :en], [:ticks, :en]]
  port :data => [:tx, :d]
  port :unused => [:rx, :d]
  port [:tx, :d_out] => :serial
  port :serial => [:rx, :d_in]
  port [:rx, :q] => :packet
  port :initial_count => [:ticks, :d]
  port [:ticks, :tc] => :terminal
  port :run_d => [:in_flight, :d]
  port :full_d => [:waiting, :d]
  port [:in_flight, :q] => :run
  port [:waiting, :q] => :full
  port :full => [:sum, :valid]
  port :packet => [:sum, :byte]
  port :ready => [:sum, :ready]
  port [:sum, :take] => :ack
  port [:sum, :total] => :total

  behavior do
    zero <= lit(0, width: 1)
    one <= lit(1, width: 1)
    unused <= lit(0, width: 8)
    initial_count <= lit(7, width: 8)
    load <= send_word & ~run & ~full & ~rst
    run_d <= load | (run & ~terminal)
    full_d <= (run & terminal) | (full & ~ack)
    start <= load
    shifting <= run
    pending <= full
    received <= packet
    take <= ack
  end
end

link = SerialSum.new('link')
edge(link, rst: 1, send_word: 0, data: 0, ready: 0)
[[0xf8, 248], [0x19, 17], [0x19, 42]].each do |byte, total|
  edge(link, rst: 0, send_word: 1, data: byte) { check(link, start: 1) }
  8.times do
    edge(link, send_word: 1, data: 0xff, ready: 0) do
      check(link, start: 0, shifting: 1, pending: 0, take: 0)
    end
  end
  edge(link, send_word: 0)
  check(link, shifting: 0, pending: 1, received: byte)
  edge(link, ready: 1) { check(link, take: 1, received: byte) }
  check(link, pending: 0, take: 0, total: total)
  printf "received %02X, total %02X\n", byte, total
end
