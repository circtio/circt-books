require_relative '02_pins'

def transmitter(byte, internal:)
  chip = wire_up(GB::Link, rst: 1, ce: 1, cpu_wr_n: 1, serial_clk_in: 1)
  edge(chip, :clk_sys)
  edge(chip, :clk_sys, rst: 0, sel_sb: 1, cpu_wr_n: 0, sb_in: byte)
  edge(chip, :clk_sys, sel_sb: 0, sel_sc: 1, sc_start_in: 1,
       sc_int_clock_in: internal ? 1 : 0)
  drive(chip, cpu_wr_n: 1, sel_sc: 0)
  chip
end

def pins_after_transfer(chip, byte)
  pins = read(chip, :sb, :sc_start, :serial_irq)
  raise pins.inspect unless pins == [byte, 0, 1]
  edge(chip, :clk_sys, ce: 0)
  raise 'missed IRQ' unless chip.get_output(:serial_irq) == 1
  edge(chip, :clk_sys, ce: 1)
  raise 'stuck IRQ' unless chip.get_output(:serial_irq) == 0
end

a = transmitter(0xa6, internal: true)
b = transmitter(0x59, internal: false)
8.times do |index|
  # Hold the peer clock high while A's counter advances.
  edge(b, :clk_sys, serial_clk_in: 1)
  511.times do |phase|
    expected = phase < 256 ? 0 : 1
    raise 'clock' unless a.get_output(:serial_clk_out) == expected
    edge(a, :clk_sys)
  end
  out_a = a.get_output(:serial_data_out)
  out_b = b.get_output(:serial_data_out)
  raise 'MSB A' unless out_a == (0xa6 >> (7 - index)) & 1
  raise 'MSB B' unless out_b == (0x59 >> (7 - index)) & 1
  # Deliver both pre-edge values at the sampling boundary.
  edge(a, :clk_sys, serial_data_in: out_b)
  edge(b, :clk_sys, serial_clk_in: 0, serial_data_in: out_a)
  next if index == 7
  [a, b].each do |chip|
    raise 'early' unless read(chip, :sc_start, :serial_irq) == [1, 0]
  end
end
pins_after_transfer(a, 0x59)
pins_after_transfer(b, 0xa6)
puts '8 shifts in 4096 internal ticks. A received 59, B received A6.'
