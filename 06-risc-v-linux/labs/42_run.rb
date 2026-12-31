require_relative '42_linux'

computer = linux
$stdout.sync = true
line = +''
say = lambda do |text|
  text.delete("\r").each_char do |letter|
    line << letter
    next unless letter == "\n"

    printf '%6.1f  %s', computer.ticks / 1e6, line
    line.clear
  end
end
say.call(computer.go(200_000).news) until line.end_with?('/ # ')
["echo $((6*7))\n", "uname -a\n"].each do |command|
  computer.type(command)
  computer.go(200_000)
  say.call(computer.news)
  say.call(computer.go(200_000).news) until line.end_with?('/ # ')
end
puts
puts "#{computer.ticks / 1_000_000} million ticks, #{computer.look(:count) / 1_000_000} million instructions"
