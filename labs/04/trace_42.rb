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

require_relative 'board'
lab = AppleBench.new([0xa9, 0x2a, 0x8d, 0, 4, 0x4c, 5, 2])
pins = {q3: 1, low_addr: 16, ram_addr: 16, ram_we: 1, d: 8, cell: 8}
rows = []
writes = []
lab.run(180) do |tick, board|
  addr, we, byte = outs(board, :ram_addr, :ram_we, :d)
  writes << [tick, addr, byte] if we == 1
  next unless (112..123).cover?(tick)
  rows << [probe(board, :q3), lab.low_address, addr, we,
           byte, lab.memory[0x0400]]
end
raise 'strobe' unless writes == (116..120).map { |t| [t, 0x0400, 42] }
raise 'RAM' unless lab.memory[0x0400] == 42
publish(pins, rows, 112)
