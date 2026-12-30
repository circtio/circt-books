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

require_relative '12_cpu'
image = fill(0 => [0xa0, 0x2a, 0x2d, 0xf0])
cpu = CPU.new
pins = {pc_out: 16, state_out: 8, mem_addr: 16, mem_read_en: 1,
        mem_write_en: 1, mem_data_out: 8, acc_out: 8, halted: 1}
rows = []
edge(cpu, rst: 1, mem_data_in: 0)
drive(cpu, clk: 0)
drive(cpu, rst: 0)
24.times do
  rows << read(cpu, *pins.keys)
  break if rows.last.last == 1
  address, writing, byte = read(cpu, :mem_addr, :mem_write_en, :mem_data_out)
  drive(cpu, mem_data_in: image[address])
  image[address] = byte if writing == 1
  drive(cpu, clk: 1)
  drive(cpu, clk: 0)
end
raise 'answer' unless image[13] == 42 && rows.last.last == 1
publish(pins, rows)
