require 'circt'

# FF46: copy 160 bytes into the memory of the objects, one per cycle
class ObjectCopy < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :enable
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  output :copying
  output :from, width: 16
  wire :page, width: 8
  wire :count, width: 8
  wire :starts

  behavior do
    copying <= (count < 160)
    from <= cat(page, count)
    dout <= mux(addr == 0x46, page, lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {page: 0, count: 255, starts: 0} do
    asked = we & (addr == 0x46)
    page <= mux(asked, din, page)
    starts <= mux(enable, asked, starts)
    count <= mux(enable, mux(starts, lit(0, width: 8),
                         mux(count < 160, count + 1, count)), count)
  end
end
