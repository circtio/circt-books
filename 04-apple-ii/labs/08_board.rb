require_relative '../../03-mos-6502/labs/23_cpu'
require_relative '../../03-mos-6502/labs/03_sum'
require_relative '02_scan'
require_relative '03_desk'
require_relative '05_screen'
require_relative '08_memory'

class AppleII < CIRCT::Component
  input :clk
  input :rst
  output :video
  output :sync
  instance :scan, Scan
  instance :screen, Screen
  instance :ram, Ram
  instance :rom, Rom
  instance :cpu, CPU6502
  port :clk => [[:scan, :clk], [:screen, :clk], [:ram, :clk], [:cpu, :clk]]
  port :clk => [:rom, :clk]
  port :rst => [[:scan, :rst], [:screen, :rst], [:cpu, :rst]]

  # The beam
  {tick: 4, column: 7, line: 9, last: 1, visible: 1}.each do |name, width|
    wire name, width: width
    port [:scan, name] => name
    port name => [:screen, name]
  end
  port [:scan, :sync] => :sync
  port [:screen, :video] => :video
  wire :scan_addr, width: 16
  port [:screen, :addr] => :scan_addr

  # The processor
  wire :addr, width: 16
  wire :from_cpu, width: 8
  wire :to_cpu, width: 8
  wire :rw
  wire :one
  port :last => [:cpu, :enable]
  port :one => [[:cpu, :ready], [:cpu, :irq_n], [:cpu, :nmi_n]]
  port :to_cpu => [:cpu, :data_in]
  port [:cpu, :addr] => :addr
  port [:cpu, :data_out] => :from_cpu
  port [:cpu, :rw] => :rw

  # The memory that they share
  wire :box, width: 16
  wire :ram_we
  wire :from_ram, width: 8
  port :box => [:ram, :addr]
  port :ram_we => [:ram, :we]
  port :from_cpu => [:ram, :din]
  port [:ram, :dout] => :from_ram
  port :from_ram => [:screen, :data_in]
  wire :rom_addr, width: 14
  wire :from_rom, width: 8
  port :rom_addr => [:rom, :addr]
  port [:rom, :dout] => :from_rom

  behavior do
    one <= 1
    cpu_turn = (tick >= 7)
    box <= mux(cpu_turn, addr, scan_addr)

    # Who's at this address?
    in_ram = ~(addr[15] & addr[14])
    in_rom = (addr[15..12] >= 13)
    ram_we <= last & in_ram & ~rw
    rom_addr <= cat(addr[13] & addr[12], addr[13] & ~addr[12], addr[11..0])
    to_cpu <= mux(in_ram, from_ram,
                  mux(in_rom, from_rom, lit(0, width: 8)))
  end
end
