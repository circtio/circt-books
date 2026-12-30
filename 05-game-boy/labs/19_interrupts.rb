require 'circt'

# Who has asked (FF0F), who may ask (FFFF), and whose turn it is
class Interrupts < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 16
  input :we
  input :din, width: 8
  output :dout, width: 8
  input :events, width: 5
  input :served
  output :irq
  output :vector, width: 3
  wire :asked, width: 5
  wire :allowed, width: 8
  wire :both, width: 5

  behavior do
    dout <= mux(addr == 0xff0f, cat(lit(7, width: 3), asked),
            mux(addr == 0xffff, allowed, lit(0xff, width: 8)))
    both <= asked & allowed[4..0]
    irq <= (both != 0)
    vector <= mux(both[0], lit(0, width: 3), mux(both[1], lit(1, width: 3),
              mux(both[2], lit(2, width: 3), mux(both[3], lit(3, width: 3),
              lit(4, width: 3)))))
  end

  sequential clock: :clk, reset: :rst, reset_values: {asked: 0, allowed: 0} do
    done = mux(served, (lit(1, width: 5) << vector)[4..0], lit(0, width: 5))
    asked <= mux(we & (addr == 0xff0f), din[4..0], asked & ~done) | events
    allowed <= mux(we & (addr == 0xffff), din, allowed)
  end
end
