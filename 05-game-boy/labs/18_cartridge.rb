require 'circt'

# The largest cartridge we'll make: 128K of ROM, 8K of RAM, and a chip
# that decides which 16K of the ROM can be seen at 4000.
class Cartridge < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  include CIRCT::DSL::Memory
  input :clk
  input :rst
  input :addr, width: 16
  input :we
  input :din, width: 8
  output :dout, width: 8

  memory :rom, depth: 131_072, width: 8
  memory :ram, depth: 8192, width: 8
  wire :place, width: 17
  wire :ram_place, width: 13
  wire :ram_we
  wire :from_rom, width: 8
  wire :from_ram, width: 8
  sync_read :from_rom, from: :rom, clock: :clk, addr: :place
  sync_write :ram, clock: :clk, enable: :ram_we, addr: :ram_place, data: :din
  sync_read :from_ram, from: :ram, clock: :clk, addr: :ram_place

  wire :bank, width: 5
  wire :ram_on

  behavior do
    place <= cat(mux(addr[14], bank[2..0], lit(0, width: 3)), addr[13..0])
    ram_place <= addr[12..0]
    in_ram = addr[15..13] == 5
    ram_we <= we & in_ram & ram_on
    dout <= mux(~addr[15], from_rom,
            mux(in_ram & ram_on, from_ram, lit(0xff, width: 8)))
  end

  sequential clock: :clk, reset: :rst, reset_values: {bank: 1, ram_on: 0} do
    ram_on <= mux(we & (addr[15..13] == 0), din[3..0] == 10, ram_on)
    chosen = mux(din[4..0] == 0, lit(1, width: 5), din[4..0])
    bank <= mux(we & (addr[15..13] == 1), chosen, bank)
  end
end
