require_relative '20_compare'

image = assemble(PICTURE_PROGRAM)
(9..15).each { |size| image[0x0100 + size] = 1 }

times, stop = timetable(largest: 8)
raise 'late' if first_late(image, times)
machine(image) do |s|
  s.runner_run_cycles(stop - 1)
  raise 'too soon' if s.peek('halted') == 1
  s.runner_run_cycles(1)
  raise 'too late' unless s.peek('halted') == 1
  raise 'picture' unless boxes(s, 0x0800, 1920).pack('C*') == picture.join
end
puts "all 1920 letters on time, and it stopped at #{stop}"
