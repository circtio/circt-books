require_relative 'sequencer'

cases = {
  [0x00, 0x8a, 0x9a, 0xbd, 0xf2, 0xff] => [6],
  [0x1a, 0x3c, 0x4e, 0x55, 0x66, 0x77, 0xe4] => [5, 6],
  [0x11, 0xf1, 0xf3] => [3, 5, 6],
  [0xa0] => [3, 6],
  [0x2a] => [7],
  [0x21] => [3, 7],
  [0x10] => [3, 4, 10, 11, 13, 6],
  [0x20] => [3, 4, 10, 11, 12],
  [0xf8, 0xf9, 0xfa] => [3, 4, 6],
  [0xcc] => [8, 6],
  [0xc0] => [3, 8, 6],
  [0xd0] => [9, 6],
  [0xf0] => [255]
}
unit = Sequencer.new('controller')
raise 'stack' unless sequence(unit, 0xd0, empty: 1).last[:halted] == 1
raise 'overflow' unless sequence(unit, 0xc0, full: 1).last[:halted] == 1

readers = [1, 3, 4, 5, 9, 10, 11, 13]
writers = [7, 8, 12]
selectors = [0, 0, 0, 1, 2, 3, 0, 3, 5, 6, 7, 8, 9, 9]
cases.each do |opcodes, tail|
  opcodes.each do |op|
    trace = sequence(unit, op)
    raise 'schedule' unless trace.map { |r| r[:state] } == [1, 2] + tail
    trace.each do |row|
      state = row[:state]
      raise 'read' unless (row[:mem_read_en] == 1) == readers.include?(state)
      raise 'write' unless (row[:mem_write_en] == 1) == writers.include?(state)
      raise 'mux' unless row[:mem_addr_sel] == selectors.fetch(state, 0)
    end
  end
end
[0xf3, 0x20, 0xd0].each do |b|
  puts '%02X' % b
  sequence(unit, b).each do |row|
    selected = row.select { |k, v| k.to_s.end_with?('_en') && v == 1 }
    puts "#{row[:state]} #{selected.keys.join(' ')} done=#{row[:done]}"
  end
end
