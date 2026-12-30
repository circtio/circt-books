require_relative '08_cpu'

memory = fill(0 => [0xf9, 0x02, 0x01], 0x0201 => [0xa0, 0x7b, 0xf0])
log = match(CPU.new, memory)
show(log)

[0xf8, 0xf9, 0xfa].each do |jump|
  [0, 7].each do |value|
    memory = fill(0 => [0xa0, value, jump, 0x23, 0x45, 0xf0],
                  0x2345 => [0xf0])
    log = match(CPU.new, memory)
    route = log.select { |row| row[0] == FETCH }.map { |row| row[2] }
    puts format('%02X with A=%d: %s  (%d cycles)', jump, value,
                route.map { |a| a.to_s(16).upcase }.join(' '), log.length)
  end
end
