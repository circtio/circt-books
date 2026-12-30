require_relative '../../labs/01/13_checksum'

class LongTotal < CIRCT::Component
  input :clk
  input :rst
  input :clear
  input :valid
  input :ready
  input :byte, width: 8
  output :total, width: 16
  wire :low, width: 8
  wire :high, width: 8
  wire :next_high, width: 8
  wire :wrapped
  wire :change

  instance :sum, Checksum
  instance :wraps, H::Register, width: 8
  %i[clk rst clear valid ready byte].each { |pin| port pin => [:sum, pin] }
  port [:sum, :total] => :low
  port [:sum, :wrap] => :wrapped
  port :clk => [:wraps, :clk]
  port :rst => [:wraps, :rst]
  port :change => [:wraps, :en]
  port :next_high => [:wraps, :d]
  port [:wraps, :q] => :high

  behavior do
    change <= wrapped | clear
    next_high <= mux(clear, lit(0, width: 8), high + lit(1, width: 8))
    total <= cat(high, low)
  end
end

unit = LongTotal.new
edge(unit, rst: 1, clear: 0, valid: 0, ready: 1, byte: 0)
drive(unit, rst: 0)
random = Random.new(1)
exact = 0
200.times do
  byte = random.rand(0..255)
  edge(unit, valid: 1, byte: byte)
  exact += byte
  check(unit, total: exact)
end
puts "total #{exact}"
edge(unit, clear: 1)
check(unit, total: 0)
