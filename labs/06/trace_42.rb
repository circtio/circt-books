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

require_relative 'echo'
require_relative 'platform'

with_board do |board, cpu|
  base = 0x8000_0000
  cpu.load_program(echo, base)
  board.set_pc(base)
  cpu.run_cycles(3)
  cpu.uart_receive_text('*')
  pins = {pc_offset: 8, data_we: 1, data_re: 1, addr_lo: 8, wdata_lo: 8,
          x10_lo: 8, tx_count: 4}
  rows = []
  writes = []
  11.times do
    pc = cpu.read_pc - base
    names = %w[data_we data_re data_addr data_wdata]
    wr, rd, addr, val = names.map { |n| cpu.sim.peek(n) }
    rows << [pc, wr, rd, addr & 255, val & 255, cpu.read_reg(10) & 255,
             cpu.uart_tx_bytes.length]
    writes << [pc, addr, val & 255] if wr == 1
    cpu.clock_cycle
  end
  raise 'bus' unless writes == [[32, UART, 42]]
  raise 'output' unless cpu.uart_tx_bytes == [42]
  publish(pins, rows, 3)
end
