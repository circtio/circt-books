require_relative '08_board'

class BankedCart < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :reset
  input :run
  input :addr, width: 16
  input :data, width: 8
  input :wr
  input :rom_mask, width: 7
  input :ram_mask, width: 2
  output :offset, width: 21
  output :ram_index, width: 2
  output :ram_enabled
  wire :low, width: 7
  wire :high, width: 7

  instance :mapper, GB::MBC1
  port :clk => [:mapper, :clk]
  port :reset => [:mapper, :reset]
  port :run => [:mapper, :ce]
  port :addr => [:mapper, :cpu_addr]
  port :data => [:mapper, :cpu_di]
  port :wr => [:mapper, :cpu_wr]
  port :rom_mask => [:mapper, :rom_mask]
  port :ram_mask => [:mapper, :ram_mask]
  port [:mapper, :rom_bank_0] => :low
  port [:mapper, :rom_bank] => :high
  port [:mapper, :ram_enable] => :ram_enabled
  port [:mapper, :ram_bank] => :ram_index

  behavior do
    offset <= cat(mux(addr[14], high, low), addr[13..0])
  end
end

map = wire_up(BankedCart, run: 1, reset: 1, rom_mask: 127, ram_mask: 3)
edge(map)
edge(map, reset: 0, wr: 1, addr: 0, data: 0x1a)
edge(map, addr: 0x2000, data: 0)
edge(map, addr: 0x4000, data: 2)
edge(map, addr: 0x6000, data: 1)
drive(map, wr: 0, addr: 3)
raise 'low window' unless map.get_output(:offset) == (64 << 14) + 3
drive(map, addr: 0x4003)
out = read(map, :offset, :ram_enabled, :ram_index)
raise out.inspect unless out == [(65 << 14) + 3, 1, 2]

code = [0x3e, 2, 0xea, 0, 0x20, 0xfa, 0, 0x40, 0x76]
boot, rom = Diagnostic.images(code, start: [0xc3, 0xfc, 0])
rom += Array.new(0x8000, 0)
rom[0x4000] = 0x11
rom[0x8000] = 0x92
board = board_for(boot, rom)
edge(map, reset: 1, rom_mask: 3)
80.times do
  lo, hi, wr, data = read(board, :ext_bus_addr, :ext_bus_a15,
                          :cart_wr, :cart_di)
  drive(map, reset: 0, addr: lo | (hi << 15), wr: wr, data: data)
  byte = rom.fetch(map.get_output(:offset))
  page = board.get_output(:boot_rom_addr)
  edge(board, :clk_sys, boot_rom_do: boot.fetch(page), cart_do: byte)
  edge(map)
end
pins = read(board, :debug_pc, :debug_acc, :debug_halt_n)
raise pins.inspect unless pins == [0x109, 0x92, 0]
puts 'Mode 1 maps banks 64/65. Board reads 92 from bank 2.'
