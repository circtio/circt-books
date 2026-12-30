require_relative '../../labs/02/13_fast'
require_relative '../../labs/02/20_predict'
require_relative '../../labs/02/19_program'

times, = timetable
first_row = times[79]
log = nil
with_simulator(CPU) do |s|
  log = quick(s, fill(0 => assemble(PICTURE_PROGRAM)), first_row + 1)
end
counts = Hash.new(0)
log.each { |row| counts[NAMES[row[0]]] += 1 }
counts.sort_by { |_, n| -n }.each { |name, n| puts format('%-9s %5d', name, n) }
raise 'wrong total' unless counts.values.sum == first_row + 1
puts "#{(100.0 * log.count { |row| row[1] == '-' } / log.length).round}% without the memory", 'ok'
