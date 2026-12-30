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

require 'circt/examples/cpu8'
model = CIRCT::Examples::CPU8
image = [0xa0, 0x2a, 0x2d, 0xf0]
lab = model::Harness.new(memory_contents: image)
pins = {pc_out: 16, state_out: 8, mem_addr: 16, mem_read_en: 1,
        mem_write_en: 1, mem_data_out: 8, acc_out: 8, halted: 1}
rows = []
24.times do
  rows << pins.keys.map { |pin| lab.cpu.get_output(pin) }
  break if lab.halted
  lab.clock_cycle
end
raise 'no halt' unless lab.halted
writes = rows.select { |r| r[4] == 1 }
raise 'one transfer' unless writes.map { |r| [r[2], r[5]] } == [[13, 42]]
raise 'destination' unless lab.memory.read(13) == 42
publish(pins, rows)
