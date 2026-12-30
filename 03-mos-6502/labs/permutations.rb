require_relative 'native_bus'
require_relative 'sort'

def clock_budget(input)
  a = input.dup
  clocks = 7
  loop do
    swaps = 0
    4.times do |j|
      x, y = a[j, 2]
      clocks += 4 if x == y
      next unless x > y
      a[j, 2] = [y, x]
      swaps += 1
    end
    return clocks + 144 if swaps == 0
    clocks += 145 + 35 * swaps
  end
end

compiled(MOS::CPU) do |sim|
  machine = CompiledBus.new(sim)
  cases = SEED.permutation.to_a + [[255, 0, 128, 127, 0], [3] * 5]
  times = cases.map do |arr|
    machine.start(SORT) { |m| m[0x10, 5] = arr }
    swaps = 0
    2_000.times do
      break if machine.get_output(:halted) == 1
      if machine.get_output(:rw).zero?
        a, d = sample(machine, :addr, :data_out)
        swaps += 1 if [a, d] == [0x20, 1]
      end
      machine.tick
    end
    expected = arr.combination(2).count { |x, y| x > y }
    raise arr.inspect unless swaps == expected
    raise arr.inspect unless machine.mem[0x10, 5] == arr.sort
    raise 'timeout' unless machine.get_output(:halted) == 1
    count = machine.get_output(:cycle_count) - 6
    raise [arr, count].inspect unless count == clock_budget(arr)
    count
  end
  puts "#{times.length} arrays, #{times.sum} clocks"
  p times.minmax
  raise unless [times.length, times.sum, times.minmax] ==
               [122, 85_507, [151, 1081]]
end
