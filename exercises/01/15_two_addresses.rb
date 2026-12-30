require_relative '../../labs/01/12_clock'

class TwoAddresses < CIRCT::Component
  input :clk
  input :rst
  input :we
  input :waddr, width: 4
  input :raddr, width: 4
  input :din, width: 8
  output :dout, width: 8
  16.times do |i|
    wire :"en#{i}"
    wire :"q#{i}", width: 8
    instance :"box#{i}", H::Register, width: 8
    port :clk => [:"box#{i}", :clk]
    port :rst => [:"box#{i}", :rst]
    port :din => [:"box#{i}", :d]
    port :"en#{i}" => [:"box#{i}", :en]
    port [:"box#{i}", :q] => :"q#{i}"
  end

  behavior do
    en0 <= we & (waddr == lit(0, width: 4))
    en1 <= we & (waddr == lit(1, width: 4))
    en2 <= we & (waddr == lit(2, width: 4))
    en3 <= we & (waddr == lit(3, width: 4))
    en4 <= we & (waddr == lit(4, width: 4))
    en5 <= we & (waddr == lit(5, width: 4))
    en6 <= we & (waddr == lit(6, width: 4))
    en7 <= we & (waddr == lit(7, width: 4))
    en8 <= we & (waddr == lit(8, width: 4))
    en9 <= we & (waddr == lit(9, width: 4))
    en10 <= we & (waddr == lit(10, width: 4))
    en11 <= we & (waddr == lit(11, width: 4))
    en12 <= we & (waddr == lit(12, width: 4))
    en13 <= we & (waddr == lit(13, width: 4))
    en14 <= we & (waddr == lit(14, width: 4))
    en15 <= we & (waddr == lit(15, width: 4))
    a = mux(raddr[1], mux(raddr[0], q3, q2), mux(raddr[0], q1, q0))
    b = mux(raddr[1], mux(raddr[0], q7, q6), mux(raddr[0], q5, q4))
    c = mux(raddr[1], mux(raddr[0], q11, q10), mux(raddr[0], q9, q8))
    d = mux(raddr[1], mux(raddr[0], q15, q14), mux(raddr[0], q13, q12))
    dout <= mux(raddr[3], mux(raddr[2], d, c), mux(raddr[2], b, a))
  end
end

unit = TwoAddresses.new
edge(unit, rst: 1, we: 0, waddr: 0, raddr: 0, din: 0)
drive(unit, rst: 0)
16.times do |i|
  edge(unit, we: 1, waddr: i, raddr: i, din: 200 - 7 * i) { check(unit, dout: 0) }
  check(unit, dout: 200 - 7 * i)
end
drive(unit, we: 0)
16.times do |i|
  drive(unit, raddr: i)
  check(unit, dout: 200 - 7 * i)
end
puts 'ok'
