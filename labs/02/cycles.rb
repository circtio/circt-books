require_relative 'checksum'

def follow(image, trace)
  model = Core::Harness.new(memory_contents: image)
  trace.each_with_index do |row, n|
    actual = read(model.cpu, *OBSERVE8, *BUS8)
    raise "diverged #{n}" unless actual == row
    if row[1] == 1 || row[8] == 1 || row[5] == 1
      puts format('%02d  %04X %02X %02X %d   %04X %d %d %02X',
                  n, *row.values_at(0, 1, 2, 3, 6, 7, 8, 9))
    end
    model.clock_cycle unless model.halted
  end
  raise 'manual counts' unless model.cycle_count == 0
  model = Core::Harness.new(memory_contents: image)
  ops = []
  18.times do
    ops << model.pc
    model.step
    break if model.halted
  end
  raise 'step' unless model.halted && model.cycle_count == trace.size - 1
  raise 'fetch' unless ops == trace.select { |r| r[1] == 1 }.map(&:first)
  puts "#{ops.size} instructions"
end

[3, 2].each do |val|
  t = verify_checksum(check: val)
  follow(checksum(check: val), t)
end
