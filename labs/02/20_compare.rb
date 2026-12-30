require_relative '20_machine'
require_relative '20_predict'

# Is each letter written in the cycle we said? Give back the first that isn't.
def first_late(image, times)
  machine(image) do |s|
    now = 0
    times.each_with_index do |time, n|
      s.runner_run_cycles(time - now)
      now = time
      on_time = s.peek('mem_write_en') == 1 &&
                s.peek('mem_addr') == 0x0800 + n
      return n unless on_time
    end
  end
  nil
end

if $PROGRAM_NAME == __FILE__
  times, = timetable
  n = first_late(assemble(PICTURE_PROGRAM), times)
  puts "letters 0 to #{n - 1} are on time"
  puts "letter #{n} is late: row #{n / 80}, column #{n % 80}, " \
       "c=(#{XS[n % 80]},#{YS[n / 80]})"
end
