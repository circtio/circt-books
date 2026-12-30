require_relative '20_compare'

def signed(byte)
  byte > 127 ? byte - 256 : byte
end

# Watch the boxes that hold count, x, y and sum while letter n is worked out.
def follow(image, n)
  times, = timetable
  machine(image) do |s|
    s.runner_run_cycles(times[n - 1])
    seen = []
    until s.peek('mem_write_en') == 1 && s.peek('mem_addr') == 0x0800 + n
      if s.peek('mem_write_en') == 1 && s.peek('mem_addr') == 0x4f
        count, _, _, x, y = boxes(s, 0x46, 5)
        seen << [count, signed(x), signed(y), s.peek('mem_data_out')]
      end
      s.runner_run_cycles(1)
    end
    seen
  end
end

if $PROGRAM_NAME == __FILE__
  puts 'count  x    y    sum  true sum'
  follow(assemble(PICTURE_PROGRAM), 97).each do |count, x, y, sum|
    puts format('%3d  %4d %4d %5d %6d', count, x, y, sum, x * x + y * y)
  end
end
