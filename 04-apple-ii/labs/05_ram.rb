require 'circt'

class Ram < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 65_536, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr
end
