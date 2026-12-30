require_relative '../../labs/01/12_clock'

class EightDeep < CIRCT::Component
  input :clk
  input :rst
  input :push
  input :pop
  input :byte, width: 8
  output :top, width: 8
  output :left, width: 4
  output :put
  output :got
  wire :free, width: 4
  wire :next_free, width: 4
  wire :storing
  wire :moving
  wire :index, width: 8

  instance :room, H::Register, width: 4
  instance :ram, H::RAM
  port :clk => [[:room, :clk], [:ram, :clk]]
  port :moving => [:room, :en]
  port :next_free => [:room, :d]
  port [:room, :q] => :free
  port :storing => [:ram, :we]
  port :index => [:ram, :addr]
  port :byte => [:ram, :din]
  port [:ram, :dout] => :top

  behavior do
    eight = lit(8, width: 4)
    one = lit(1, width: 4)
    can_push = push & ~pop & (free != lit(0, width: 4)) & ~rst
    can_pop = pop & ~push & (free != eight) & ~rst
    storing <= can_push
    moving <= can_push | can_pop | rst
    next_free <= mux(rst, eight, mux(can_push, (free - one)[3..0],
                                     (free + one)[3..0]))
    below = local(:below, free - one, width: 4)
    index <= cat(lit(0, width: 5), mux(can_push, below[2..0], free[2..0]))
    left <= free
    put <= can_push
    got <= can_pop
  end
end

unit = EightDeep.new
edge(unit, rst: 1, push: 0, pop: 0, byte: 0)
drive(unit, rst: 0)
check(unit, left: 8)
edge(unit, pop: 1) { check(unit, got: 0) }
1.upto(8) { |i| edge(unit, push: 1, pop: 0, byte: 10 * i) { check(unit, put: 1) } }
edge(unit, byte: 99) { check(unit, put: 0, left: 0) }
8.downto(1) { |i| edge(unit, push: 0, pop: 1) { check(unit, got: 1, top: 10 * i) } }
edge(unit) { check(unit, got: 0) }
puts 'ok'
