require 'circt'

# The simplest cartridge: 32K of ROM and nothing else
class Cartridge < CIRCT::Component
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :addr, width: 16
  input :we
  input :din, width: 8
  output :dout, width: 8
  memory :rom, depth: 32_768, width: 8
  wire :place, width: 15
  wire :from_rom, width: 8
  sync_read :from_rom, from: :rom, clock: :clk, addr: :place

  behavior do
    place <= addr[14..0]
    dout <= mux(addr[15], lit(0xff, width: 8), from_rom)
  end
end
