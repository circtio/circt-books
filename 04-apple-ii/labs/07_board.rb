require_relative '../../03-mos-6502/labs/23_cpu'
require_relative '../../03-mos-6502/labs/03_sum'
require_relative '02_scan'
require_relative '03_desk'
require_relative '05_screen'
require_relative '05_ram'

class AppleII < CIRCT::Component
  input :clk
  input :rst
  output :video
  output :sync
  instance :scan, Scan
  instance :screen, Screen
  instance :ram, Ram
  instance :cpu, CPU6502
  port :clk => [[:scan, :clk], [:screen, :clk], [:ram, :clk], [:cpu, :clk]]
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

  behavior do
    one <= 1
    cpu_turn = (tick >= 7)
    box <= mux(cpu_turn, addr, scan_addr)
    ram_we <= last & ~rw
    to_cpu <= from_ram
  end
end
