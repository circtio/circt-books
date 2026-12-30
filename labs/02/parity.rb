require_relative 'native'
require_relative 'checksum'

[3, 2].each do |b|
  image = checksum(check: b)
  trace = verify_checksum(check: b)
  launch(image) do |s|
    pins = (OBSERVE8 + BUS8).map(&:to_s)
    trace.each_with_index do |row, n|
      actual = pins.map { |name| s.peek(name) }
      raise [n, actual, row].inspect unless actual == row
      s.runner_run_cycles(1) unless row[5] == 1
    end
    puts "matched all #{trace.size} samples"
    p ram_bytes(s, 12, 4), ram_bytes(s, 0x0b2a, 1)
    s.reset
    raise "reset" unless pins.map { |name| s.peek(name) } == trace.first
    raise "RAM reset" unless ram_bytes(s, 0x0b2a, 1) == [trace.last[2]]
  end
end
