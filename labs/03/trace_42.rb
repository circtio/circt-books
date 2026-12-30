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

require 'circt/examples/mos6502'
chip = CIRCT::Examples::MOS6502
cpu = chip::CPU.new('cpu').cache_combinational_behavior!(static_expressions: true)
mem = chip::Memory.new('mem')
image = [0xa9, 0x2a, 0x85, 0x0d, 0xea, 0xea]
image.each_with_index { |b, i| mem.write(0x0200 + i, b) }
mem.write(0xfffc, 0)
mem.write(0xfffd, 2)
lab = chip::Harness.new(mem, cpu: cpu)
pins = {reg_pc: 16, addr: 16, sync: 1, rw: 1, data_out: 8,
        reg_a: 8, opcode: 8, state: 8}
rows = []
10.times do
  cpu.set_input(:clk, 0)
  cpu.propagate
  rows << pins.keys.map { |pin| cpu.get_output(pin) }
  lab.clock_cycle
end
stores = rows.select { |r| r[3].zero? }
raise 'write' unless stores.map { |r| [r[1], r[4]] } == [[13, 42]]
raise 'memory' unless mem.read(13) == 42
publish(pins, rows)
