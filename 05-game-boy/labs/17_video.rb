require 'circt'

# The registers of the screen, from FF40 to FF4B
class VideoRegisters < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :addr, width: 8
  input :we
  input :din, width: 8
  output :dout, width: 8
  input :line, width: 8
  output :control, width: 8
  output :scy, width: 8
  output :scx, width: 8
  output :bgp, width: 8
  output :wy, width: 8
  output :wx, width: 8

  behavior do
    dout <= case_select(addr, {
      0x40 => control, 0x42 => scy, 0x43 => scx, 0x44 => line,
      0x47 => bgp, 0x4a => wy, 0x4b => wx
    }, default: lit(0xff, width: 8))
  end

  sequential clock: :clk, reset: :rst, reset_values: {
    control: 0, scy: 0, scx: 0, bgp: 0, wy: 0, wx: 0
  } do
    control <= mux(we & (addr == 0x40), din, control)
    scy <= mux(we & (addr == 0x42), din, scy)
    scx <= mux(we & (addr == 0x43), din, scx)
    bgp <= mux(we & (addr == 0x47), din, bgp)
    wy <= mux(we & (addr == 0x4a), din, wy)
    wx <= mux(we & (addr == 0x4b), din, wx)
  end
end
