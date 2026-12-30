require_relative 'monitor'
require_relative 'raster'
require 'circt/sim/rust'
require 'tmpdir'

class TextComputer < CIRCT::HDL::Component
  instance :board, Apple::Apple2
  instance :screen, TextTap
  Apple::Apple2._port_defs.each do |pin|
    name = pin[:name]
    if pin[:direction] == :in
      input name, width: pin[:width]
      port name => [:board, name]
    else
      output name, width: pin[:width]
      port [:board, name] => name
    end
  end
  output :dot
  output :valid
  output :first
  port :clk_14m => [:screen, :clk]
  port :ram_do => [:screen, :data]
  port :flash_clk => [:screen, :flash_clk]
  port :pre_phase_zero => [:screen, :pre]
  port :hbl => [:screen, :hbl]
  port :vbl => [:screen, :vbl]
  port [:screen, :pixel] => :dot
  port [:screen, :sample] => :valid
  port [:screen, :capture] => :first
end

def pattern(row, col)
  0xc0 | ((40 * row + col) & 63)
end

def expected_cell(line, col)
  row = line / 8
  byte = pattern(row, col)
  byte = 0xc2 if row == 0 && col == 0
  byte = 0xc1 if row == 0 && col == 39
  index = 8 * (byte & 63) + line % 8
  bits = Apple::CharacterROM::CHARACTER_DATA.fetch(index)
  dots = [0, *Array.new(5) { |j| bits[j] }, 0].join
  [cell_address(row, col), byte, dots]
end

def capture_text(s, mem)
  events = scans(0x1c, 0x32)
  {clk_14m: 0, reset: 1, flash_clk: 0, ram_do: 0, pd: 0, pause: 0,
   ps2_clk: 1, ps2_data: 1, gameport: 0}.each { |k, v| s.poke(k, v) }
  s.evaluate
  seen_blank = false
  start = finish = nil
  cells, writes = [], []
  1.upto(500_000) do |tick|
    s.poke(:reset, 0) if tick == 15
    if events.key?(tick)
      clk, bit = events[tick]
      s.poke(:ps2_clk, clk).poke(:ps2_data, bit)
    end
    s.poke(:clk_14m, 0).evaluate
    address = s.peek(:ram_addr)
    byte = mem.fetch(address)
    s.poke(:ram_do, byte).evaluate
    s.poke(:clk_14m, 1).commit
    if s.peek(:ram_we) == 1
      a, data = s.peek(:ram_addr), s.peek(:d)
      raise 'write outside RAM' unless a < 0xc000
      mem[a] = data
      writes << [tick, a, data]
    end
    blank = s.peek(:vbl) == 1
    seen_blank ||= blank
    start ||= tick if seen_blank && !blank
    next unless start
    finish ||= tick if blank
    if s.peek(:first) == 1
      raise 'no first dot' unless s.peek(:valid) == 1
      cells << [tick, address, byte, +'']
    end
    if s.peek(:valid) == 1
      t, _, _, dots = cells.fetch(-1)
      raise 'dot cadence' unless tick == t + 2 * dots.size
      dots << s.peek(:dot).to_s
    end
    break if finish && tick >= finish + 14
  end
  p writes, [start, finish], cells.first, cells.last
  raise 'no vertical limits' unless start && finish
  raise 'write strobes' unless writes ==
    (564..568).map { |n| [n, 0x427, 0xc1] } +
    (1419..1423).map { |n| [n, 0x400, 0xc2] }
  cells
end

mem = Array.new(65_536, 0)
mem[0x200, ECHO.size] = ECHO
mem[0xfffc, 2] = [0, 2]
24.times do |row|
  40.times { |col| mem[cell_address(row, col)] = pattern(row, col) }
end
design = CIRCT.compile(TextComputer, frontend: :ruby)
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :jit, cache: dir) do |s|
    cells = capture_text(s, mem)
    raise 'count' unless cells.size == 192 * 40
    cells.each_with_index do |(tick, addr, data, dots), i|
      line, col = i.divmod(40)
      want = expected_cell(line, col)
      raise "mismatch #{i}: #{[tick, addr, data, dots]} vs #{want}" unless [addr, data, dots] == want
      raise 'position' unless tick == cells[0][0] + line * 912 + col * 14
    end
    puts "#{cells.size} glyph rows, #{cells.sum { |c| c.last.size }} dots"
    8.times do |line|
      puts [cells[40 * line], cells[40 * line + 39]].map(&:last)
        .join('  ').tr('01', '.#')
    end
  end
end
