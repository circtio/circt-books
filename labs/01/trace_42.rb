# Rows are ordered snapshots. A VCD tick is one sample, not a hardware delay.
def publish(pins, rows, start = 0)
  rows.each do |row|
    raise 'columns' unless row.size == pins.size
    row.zip(pins.values).each do |v, bits|
      raise 'value out of range' unless (0...(1 << bits)).cover?(v)
    end
  end
  unless ENV['VCD'] == '1'
    puts "sample #{pins.keys.join(' ')}"
    rows.each_with_index do |row, i|
      puts "#{start + i} " + row.map { |v| v.to_s(16).upcase }.join(' ')
    end
    return
  end

  puts '$timescale 1 ns $end', '$scope module bench $end'
  ids = ('a'..'z').first(pins.size)
  pins.each_with_index do |(name, bits), n|
    puts "$var wire #{bits} #{ids.fetch(n)} #{name} $end"
  end
  puts '$upscope $end', '$enddefinitions $end'
  rows.each_with_index do |row, i|
    puts "##{start + i}"
    row.each_with_index do |v, n|
      bits = pins.values[n]
      puts (bits == 1 ? v.to_s : "b#{v.to_s(2)} ") + ids[n]
    end
  end
  puts "##{start + rows.size}"
end

require 'circt/components'
class CapturedSum < CIRCT::HDL::Component
  input :a, width: 8
  input :b, width: 8
  input :cin
  input :clk
  input :rst
  input :en
  output :sum, width: 8
  output :cout
  output :overflow
  output :q, width: 8
  instance :add, CIRCT::HDL::RippleCarryAdder, width: 8
  instance :reg, CIRCT::HDL::Register, width: 8
  port :a => [:add, :a]
  port :b => [:add, :b]
  port :cin => [:add, :cin]
  port [:add, :sum] => :sum
  port [:add, :sum] => [:reg, :d]
  port [:add, :cout] => :cout
  port [:add, :overflow] => :overflow
  port :clk => [:reg, :clk]
  port :rst => [:reg, :rst]
  port :en => [:reg, :en]
  port [:reg, :q] => :q
end

c = CapturedSum.new('capture')
rows = []
[[1, 1, 1, 2], [0, 1, 21, 21], [0, 0, 127, 1], [0, 1, 255, 1],
 [0, 1, 130, 128], [1, 1, 42, 0]].each do |rst, en, a, b|
  [0, 1].each do |clk|
    {clk: clk, rst: rst, en: en, a: a, b: b, cin: 0}.each do |k, v|
      c.set_input(k, v)
    end
    c.propagate
    out = %i[sum cout overflow q].map { |k| c.get_output(k) }
    rows << [clk, rst, en, a, b, *out]
  end
end

raise 'state' unless rows.map(&:last) == [0,0,0,42,42,42,42,0,0,2,0,0]
flags = rows.each_slice(2).map { |_, hi| hi[6, 2] }
raise 'flags' unless flags == [[0,0], [0,0], [0,1], [1,0], [1,1], [0,0]]
publish({clk: 1, rst: 1, en: 1, a: 8, b: 8, sum: 8, cout: 1,
         overflow: 1, q: 8}, rows)
