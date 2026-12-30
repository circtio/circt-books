require_relative '../../03-mos-6502/labs/23_cpu'
require_relative '../../03-mos-6502/labs/03_sum'
require_relative '16_scan'
require_relative '03_desk'
require_relative '17_screen'
require_relative '08_memory'
require_relative '11_keyboard'
require_relative '14_switches'
require_relative '19_knobs'

class AppleII < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :key_clk
  input :key_data
  input :knob0, width: 8
  input :knob1, width: 8
  input :button0
  input :button1
  output :video
  output :sync
  output :speaker
  instance :scan, Scan
  instance :screen, Screen
  instance :ram, Ram
  instance :rom, Rom
  instance :cpu, CPU6502
  instance :keyboard, Keyboard
  instance :switches, Switches
  instance :knobs, Knobs
  port :clk => [[:scan, :clk], [:screen, :clk], [:ram, :clk], [:cpu, :clk]]
  port :clk => [:rom, :clk]
  port :clk => [:keyboard, :clk]
  port :clk => [:switches, :clk]
  port :clk => [:knobs, :clk]
  port :rst => [[:scan, :rst], [:screen, :rst], [:cpu, :rst]]
  port :rst => [:keyboard, :rst]
  port :rst => [:switches, :rst]
  port :rst => [:knobs, :rst]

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
  wire :fields, width: 5
  wire :flash
  port :flash => [:screen, :flash]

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

  # The keyboard
  wire :key, width: 8
  wire :key_taken
  port :key_clk => [:keyboard, :key_clk]
  port :key_data => [:keyboard, :key_data]
  port :key_taken => [:keyboard, :taken]
  port [:keyboard, :key] => :key

  # The switches
  wire :touched
  wire :low, width: 8
  port :touched => [:switches, :touched]
  port :low => [:switches, :addr]
  %i[text mixed page2 hires].each do |name|
    wire name
    port [:switches, name] => name
    port name => [:screen, name]
  end
  port [:switches, :speaker] => :speaker

  # The knobs and their buttons
  wire :from_knobs
  port :last => [:knobs, :last]
  port :touched => [:knobs, :touched]
  port :low => [:knobs, :addr]
  %i[knob0 knob1 button0 button1].each { |name| port name => [:knobs, name] }
  port [:knobs, :answer] => :from_knobs

  # Counts pictures, for the flashing
  sequential clock: :clk, reset: :rst, reset_values: {fields: 0} do
    done = last & (column == 64) & (line == 261)
    fields <= mux(done, fields + 1, fields)
  end

  behavior do
    one <= 1
    flash <= fields[4]
    cpu_turn = (tick >= 7)
    box <= mux(cpu_turn, addr, scan_addr)

    # Who's at this address?
    in_ram = ~(addr[15] & addr[14])
    in_rom = (addr[15..12] >= 13)
    in_keys = (addr[15..4] == 0xc00)
    ram_we <= last & in_ram & ~rw
    rom_addr <= cat(addr[13] & addr[12], addr[13] & ~addr[12], addr[11..0])
    in_knobs = (addr[15..4] == 0xc06)
    others = mux(in_keys, key, mux(in_knobs, cat(from_knobs, lit(0, width: 7)),
                                   lit(0, width: 8)))
    to_cpu <= mux(in_ram, from_ram,
                  mux(in_rom, from_rom, others))
    key_taken <= last & (addr[15..4] == 0xc01)
    touched <= last & (addr[15..8] == 0xc0)
    low <= addr[7..0]
  end
end
