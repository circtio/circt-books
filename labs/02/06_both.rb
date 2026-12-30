require_relative '06_cpu'

[0x89, 0x99, 0xb9].each do |jump|
  [0, 1].each do |value|
    memory = fill(0 => [0x1a, jump, 0x3a, 0xf0], 9 => [0xf0], 10 => [value])
    log = match(CPU.new, memory)
    route = log.select { |row| row[0] == FETCH }.map { |row| row[2] }
    puts format('%02X with A=%d: %s', jump, value, route.join(' '))
  end
end
