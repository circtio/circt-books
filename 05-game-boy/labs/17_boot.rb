require 'circt'

# 256 bytes with the first program
class BootRom < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :addr, width: 8
  output :dout, width: 8
  memory :bytes, depth: 256, width: 8
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr
end
