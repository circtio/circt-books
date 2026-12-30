require_relative 'native'
require_relative 'checksum'

image = checksum
raise 'encoding' unless image[0x27, 4] == [253, 0x2c, 0xa0, 3]
launch(image) do |s|
  counts = Hash.new(0)
  256.times do |data|
    256.times do |check|
      s.reset
      s.runner_load_memory([data, 0x2c, 0xa0, check], 0x27, false)
      s.runner_load_memory([0], 0x0b2a, false)
      s.runner_run_cycles(64)
      sum = (data + check) % 256
      expected = sum.zero? ? 'Y' : 'N'
      value = ram_bytes(s, 0x0b2a, 1).first
      result = ram_bytes(s, 12, 2)
      raise 'halt' unless s.peek('halted') == 1 && s.peek('pc_out') == 58
      unless result == [data, sum] && value == expected.ord
        raise [data, check, result, value].inspect
      end
      counts[expected] += 1
    end
  end
  p counts
  raise 'coverage' unless counts == {'Y' => 256, 'N' => 65_280}
end
