require_relative '../../labs/02/13_fast'
require_relative '../../labs/02/20_predict'
require_relative '../../labs/02/19_program'

instructions = PICTURE_PROGRAM.lines.map do |line|
  words = tidy(line)
  words = words.drop(1) if words.any? && words.first.end_with?(':')
  words
end
instructions = instructions.reject do |words|
  words.empty? || words[1] == '=' || %w[AT BYTES].include?(words.first)
end
moves = instructions.count { |words| %w[LDA STA].include?(words.first) }
puts "written: #{moves} of #{instructions.length}"

times, = timetable
log = nil
with_simulator(CPU) do |s|
  log = quick(s, fill(0 => assemble(PICTURE_PROGRAM)), times[79] + 1)
end
done = log.select { |row| row[0] == FETCH }.map { |row| row[3] / 16 }
puts "carried out: #{done.count { |code| code == 1 || code == 2 }} of #{done.length}"
puts 'ok'
