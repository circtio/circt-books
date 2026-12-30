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

require_relative '04_fetch'
cpu = processor
program = [0x21, 0, 0x80, 0x36, 0x2a, 0x76]
mem = wire_up(GB::DPRAM, clock_a: 0, clock_b: 0, wren_b: 0, address_b: 0)
pins = {addr_bus: 16, m: 3, t: 3, rd_n: 1, wr_n: 1, mreq_n: 1,
        data_out: 8, accept: 1, q_b: 8}
rows = []
28.times do |n|
  t_step(cpu, program) do |addr|
    m, t, rd, wr, req, byte = read(cpu, :debug_m_cycle, :debug_t_state,
                                   :rd_n, :wr_n, :mreq_n, :data_out)
    fire = (req == 0 && wr == 0 && t == 3 && addr >> 13 == 4) ? 1 : 0
    rows << [addr, m, t, rd, wr, req, byte, fire, mem.get_output(:q_b)]
    edge(mem, :clock_a, address_a: addr & 0x1fff, data_a: byte, wren_a: fire)
    edge(mem, :clock_b)
  end
end
raise 'write' unless rows.map { |r| r[7] }.sum == 1 && rows[22][7] == 1
raise 'read' unless rows[23].last == 42 && mem.read_mem(0) == 42
publish(pins, rows[16..27], 16)
