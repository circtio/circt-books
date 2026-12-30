require_relative '10_clock'

class ByteStack < CIRCT::Component
  input :clk
  input :rst
  input :push
  input :pop
  input :byte, width: 8
  output :top, width: 8
  output :sp, width: 3
  output :put
  output :got
  wire :p, width: 3
  wire :empty
  wire :full
  wire :storing
  wire :taking
  wire :index, width: 8

  instance :ptr, H::StackPointer, width: 3, initial_rhdl: 7
  instance :ram, H::RAM
  port :clk => [[:ptr, :clk], [:ram, :clk]]
  port :rst => [:ptr, :rst]
  port :storing => [[:ptr, :push], [:ram, :we]]
  port :taking => [:ptr, :pop]
  port [:ptr, :q] => :p
  port [:ptr, :empty] => :empty
  port [:ptr, :full] => :full
  port :index => [:ram, :addr]
  port :byte => [:ram, :din]
  port [:ram, :dout] => :top

  behavior do
    storing <= push & ~pop & ~full & ~rst
    taking <= pop & ~push & ~empty & ~rst
    addr = local(:wide_sp, cat(lit(0, width: 5), p), width: 8)
    index <= mux(storing, addr, addr + lit(1, width: 8))
    sp <= p
    put <= storing
    got <= taking
  end
end

u = ByteStack.new('stack')
edge(u, rst: 1, push: 0, pop: 0, byte: 0)
check(u, sp: 7)
edge(u, rst: 0, pop: 1) { check(u, got: 0) }
edge(u, push: 1, pop: 1) { check(u, put: 0, got: 0) }
1.upto(7) do |i|
  edge(u, push: 1, pop: 0, byte: 10 * i) { check(u, put: 1, sp: 8 - i) }
end
edge(u, byte: 99) { check(u, sp: 0, put: 0) }
popped = []
7.downto(1) do |i|
  edge(u, push: 0, pop: 1) do
    check(u, got: 1, top: 10 * i)
    popped << u.get_output(:top)
  end
end
check(u, sp: 7, got: 0)
p popped

raw = H::StackPointer.new(width: 3, initial_rhdl: 7)
edge(raw, rst: 1, push: 0, pop: 0)
edge(raw, rst: 0, push: 1, pop: 1)
check(raw, q: 6)
edge(raw, push: 0, pop: 1)
check(raw, q: 7, empty: 1)
edge(raw)
check(raw, q: 0, full: 1)
edge(raw, push: 1, pop: 0)
check(raw, q: 7, empty: 1)
puts 'Raw pointer wraps in both directions'
