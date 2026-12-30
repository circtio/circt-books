require 'circt'

# 48K that can be written
class Ram < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :we
  input :addr, width: 16
  input :din, width: 8
  output :dout, width: 8
  memory :bytes, depth: 49_152, width: 8
  sync_write :bytes, clock: :clk, enable: :we, addr: :addr, data: :din
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr
end

# 12K that can't, for the addresses from D000 to FFFF
class Rom < CIRCT::Component
  include CIRCT::DSL::Memory
  input :clk
  input :addr, width: 14
  output :dout, width: 8
  memory :bytes, depth: 12_288, width: 8
  sync_read :dout, from: :bytes, clock: :clk, addr: :addr
end

# What to put into the ROM for a program
def rom_of(text, names = {})
  fill(assemble(text, names))[0xd000, 12_288]
end
