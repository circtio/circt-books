require_relative '02_pins'

chip = wire_up(GB::HDMA, ce: 1, reset: 1)
edge(chip)
[0xc1, 0x23, 0x04, 0x56, 0x81].each_with_index do |byte, index|
  edge(chip, reset: 0, wr: 1, sel_reg: 1, addr: index + 1,
       din: byte, lcd_mode: 3)
end
drive(chip, wr: 0, lcd_mode: 0)
trace = 32.times.map do
  pins = read(chip, :hdma_rd, :hdma_source_addr, :hdma_target_addr, :dout)
  edge(chip)
  pins
end
# A characterization of this revision. Revisit if the controller changes.
raise "changed #{trace.first.inspect}" unless
  trace.uniq == [[0, 0xc120, 0x2450, 0x80]]
puts '32 HBlank clocks, no read request, HDMA5 reports inactive'
