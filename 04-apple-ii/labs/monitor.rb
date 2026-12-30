require_relative 'glyph'
require_relative 'echo'
require_relative 'serial'

class TextTap < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :pre
  input :hbl
  input :vbl
  input :data, width: 8
  input :flash_clk
  output :pixel
  output :sample
  output :capture
  wire :old_pre
  wire :old_active
  wire :row, width: 3
  wire :elapsed, width: 4
  wire :load
  wire :shift
  instance :line, GlyphLine
  port :clk => [:line, :clk]
  port :load => [:line, :load]
  port :shift => [:line, :shift]
  port :row => [:line, :row]
  port :data => [:line, :dl]
  port :flash_clk => [:line, :flash_clk]
  port [:line, :pixel] => :pixel

  behavior do
    load <= pre & ~old_pre & ~hbl & ~vbl
    shift <= elapsed[0] & (elapsed < lit(12, width: 4))
  end

  sequential clock: :clk, reset_values: {
    old_pre: 0, old_active: 0, row: 0, elapsed: 12, sample: 0, capture: 0
  } do
    old_pre <= pre
    old_active <= ~hbl & ~vbl
    next_line = mux(hbl & old_active, (row + lit(1, width: 3))[2..0], row)
    row <= mux(vbl, lit(0, width: 3), next_line)
    limit = lit(12, width: 4)
    inc = mux(elapsed < limit, elapsed + lit(1, width: 4), limit)
    elapsed <= mux(load, lit(0, width: 4), inc)
    sample <= load | shift
    capture <= load
  end
end

if __FILE__ == $PROGRAM_NAME
  lab = AppleBench.new(ECHO)
  events = scans(0x1c, 0x32)
  monitor = TextTap.new('text')
  monitor.cache_combinational_behavior!(static_expressions: true)
  cells = []
  1.upto(12_780) do |tick|
    b = lab.board
    send_pins(b, events, tick)
    lab.cycle
    pre, hbl, vbl = outs(b, :pre_phase_zero, :hbl, :vbl)
    byte = b.inputs.fetch(:ram_do).get
    drive(monitor, clk: 0, pre: pre, hbl: hbl, vbl: vbl, data: byte, flash_clk: 0)
    drive(monitor, clk: 1)
    capture, sample, pixel = outs(monitor, :capture, :sample, :pixel)
    if capture == 1
      cells << [tick, lab.low_address, byte, probe(b, :dl), +'']
    end
    cells.last.last << pixel.to_s if sample == 1
  end
  p cells.first, cells[39]
  raise 'first eight lines' unless cells.size == 320
  raise 'timing' unless [cells.first[0], cells[39][0]] == [5823, 6369]
  cells.each_slice(40).with_index do |line, row|
    first, last = line.first, line.last
    raise 'addresses' unless line.map { |c| c[1] } == (0x400..0x427).to_a
    raise 'bytes' unless [first[2], last[2]] == [0xc2, 0xc1]
    raise 'B' unless first.last == glyph_bits(0xc2, row)
    raise 'A' unless last.last == glyph_bits(0xc1, row)
    puts [first.last, last.last].join('  ').tr('01', '.#')
  end
end
