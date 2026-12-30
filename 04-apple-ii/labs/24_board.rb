require_relative '../../03-mos-6502/labs/23_cpu'
require_relative '../../03-mos-6502/labs/03_sum'
require_relative '16_scan'
require_relative '03_desk'
require_relative '17_screen'
require_relative '08_memory'
require_relative '11_keyboard'
require_relative '14_switches'
require_relative '19_knobs'
require_relative '20_printer'
require_relative '21_drive'
require_relative '22_card'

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
  input :printed
  output :video
  output :sync
  output :speaker
  output :paper, width: 8
  output :printing
  instance :scan, Scan
  instance :screen, Screen
  instance :ram, Ram
  instance :rom, Rom
  instance :cpu, CPU6502
  instance :keyboard, Keyboard
  instance :switches, Switches
  instance :knobs, Knobs
  instance :printer, Printer
  instance :disk, DiskCard
  instance :drive, Drive
  port :clk => [[:scan, :clk], [:screen, :clk], [:ram, :clk], [:cpu, :clk]]
  port :clk => [:rom, :clk]
  port :clk => [:keyboard, :clk]
  port :clk => [:switches, :clk]
  port :clk => [:knobs, :clk]
  port :clk => [:printer, :clk]
  port :clk => [[:disk, :clk], [:drive, :clk]]
  port :rst => [[:scan, :rst], [:screen, :rst], [:cpu, :rst]]
  port :rst => [:keyboard, :rst]
  port :rst => [:switches, :rst]
  port :rst => [:knobs, :rst]
  port :rst => [:printer, :rst]
  port :rst => [[:disk, :rst], [:drive, :rst]]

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

  # The slots: a printer in number 1, and a disk drive in number 6
  wire :card_rom, width: 8
  wire :card_box, width: 8
  wire :cards, width: 8
  wire :from_printer, width: 8
  wire :printer_box
  wire :printer_write
  port :low => [:printer, :addr]
  port :printer_box => [:printer, :device]
  port :printer_write => [:printer, :write]
  port :from_cpu => [:printer, :data_in]
  port :printed => [:printer, :printed]
  port [:printer, :dout] => :from_printer
  port [:printer, :paper] => :paper
  port [:printer, :printing] => :printing
  wire :from_disk, width: 8
  wire :disk_box
  wire :disk_touched
  wire :magnets, width: 4
  wire :motor
  wire :pulse
  port :low => [:disk, :addr]
  port :disk_box => [:disk, :device]
  port :disk_touched => [:disk, :touched]
  port [:disk, :dout] => :from_disk
  port [:disk, :magnets] => :magnets
  port [:disk, :motor] => :motor
  port :magnets => [:drive, :magnets]
  port :motor => [:drive, :motor]
  port [:drive, :pulse] => :pulse
  port :pulse => [:disk, :pulse]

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

    # Slot n has the page Cn and sixteen boxes from C080 + 16n.
    card_rom <= mux(addr[15..11] == 0b11000, lit(1, width: 8) << addr[10..8],
                    lit(0, width: 8))
    card_box <= mux(addr[15..7] == 0b110000001, lit(1, width: 8) << addr[6..4],
                    lit(0, width: 8))
    cards <= mux(card_rom[1] | card_box[1], from_printer,
                 mux(card_rom[6] | card_box[6], from_disk, others))
    printer_box <= card_box[1]
    printer_write <= last & card_box[1] & ~rw
    disk_box <= card_box[6]
    disk_touched <= last & card_box[6]
    to_cpu <= mux(in_ram, from_ram,
                  mux(in_rom, from_rom, cards))
    key_taken <= last & (addr[15..4] == 0xc01)
    touched <= last & (addr[15..8] == 0xc0)
    low <= addr[7..0]
  end
end
