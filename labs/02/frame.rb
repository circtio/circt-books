require_relative 'native'
require_relative 'renderer'
require_relative 'budget'

# Locate the first nonzero byte in each previously blank cell.
def bounds(image)
  launch(image) do |s|
    raise 'dirty screen' unless ram_bytes(s, FRAME, COLS * ROWS).all?(&:zero?)
    clock = 0
    Array.new(COLS * ROWS) do |i|
      loop do
        raise 'stalled plot' if clock >= 9_000_000
        s.runner_run_cycles(80)
        clock += 80
        current, after = ram_bytes(s, FRAME + i, 2)
        next if current.zero?
        raise 'stride too large' unless after.zero?
        break clock
      end
    end
  end
end

# Replay deterministically. The target byte becomes visible after the write.
def record(image, timing: nil)
  upper = bounds(image)
  launch(image) do |s|
    bytes, counters, clocks = [], [], []
    tick = 0
    upper.each_with_index do |limit, i|
      gap = limit - 80 - tick
      raise 'overlap' if gap.negative?
      s.runner_run_cycles(gap) if gap.positive?
      tick += gap
      address = FRAME + i
      until s.peek('mem_write_en') == 1 && s.peek('mem_addr') == address
        raise 'missing request' if tick >= limit
        s.runner_run_cycles(1)
        tick += 1
      end
      raise 'wrong state' unless s.peek('state_out') == 12
      raise 'old value' unless ram_bytes(s, address, 1) == [0]
      bytes << s.peek('mem_data_out')
      counters << ram_bytes(s, 0x46, 1).first
      clocks << tick
      s.runner_run_cycles(1)
      tick += 1
      raise 'store' unless ram_bytes(s, address, 1).first == bytes.last
    end
    200.times do
      break if s.peek('halted') == 1
      s.runner_run_cycles(1)
      tick += 1
    end
    raise 'stop' unless s.peek('halted') == 1 && s.peek('pc_out') == 0x588
    raise 'full frame' unless bytes == ram_bytes(s, FRAME, COLS * ROWS)
    raise 'dots and hashes' unless bytes.pack('C*') == expected.join
    if timing
      predicted, stop = timing
      index = clocks.each_index.find { |i| clocks[i] != predicted[i] }
      raise "clock at #{index}" if index
      raise 'halt clock' unless tick == stop
    end
    puts "first #{clocks.first}, last #{clocks.last}, halt #{tick}"
    puts "cell 810 at #{clocks[810]} writes #{bytes[810]}"
    puts "iterations #{counters.sum}, histogram #{counters.tally.sort}"
    counters
  end
end

if $PROGRAM_NAME == __FILE__
  records = record(assembled, timing: schedule)
  expected_counts = Y_GRID.flat_map do |ci|
    X_GRID.map { |cr| byte_orbit(cr, ci).last }
  end
  raise 'counts' unless records == expected_counts
end
