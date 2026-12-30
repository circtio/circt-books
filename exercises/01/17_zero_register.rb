require_relative '../../labs/01/12_clock'

class ZeroFile < CIRCT::Component
  input :clk
  input :we
  input :waddr, width: 3
  input :raddr1, width: 3
  input :raddr2, width: 3
  input :wdata, width: 8
  output :rdata1, width: 8
  output :rdata2, width: 8
  wire :one, width: 8
  wire :two, width: 8

  instance :file, H::RegisterFile
  %i[clk we waddr raddr1 raddr2 wdata].each { |pin| port pin => [:file, pin] }
  port [:file, :rdata1] => :one
  port [:file, :rdata2] => :two

  behavior do
    none = lit(0, width: 8)
    rdata1 <= mux(raddr1 == lit(0, width: 3), none, one)
    rdata2 <= mux(raddr2 == lit(0, width: 3), none, two)
  end
end

unit = ZeroFile.new
8.times { |i| edge(unit, we: 1, waddr: i, raddr1: i, raddr2: 0, wdata: 99 - i) }
8.times do |i|
  drive(unit, we: 0, raddr1: i, raddr2: i)
  want = i == 0 ? 0 : 99 - i
  check(unit, rdata1: want, rdata2: want)
end
puts 'ok'
