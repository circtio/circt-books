require_relative 'change'

REMAINDER = <<~END
  number = 10
  into   = 11
  answer = 12
          LDA number
          DIV into
          MUL into
          STA answer
          LDA number
          SUB answer
          STA answer
          HLT
END

[[200, 7], [6, 7], [255, 1], [49, 7]].each do |a, b|
  memory = fill(0 => assemble(REMAINDER), 10 => [a, b])
  raise 'it runs into box 10' if assemble(REMAINDER).length > 10

  log = match(CPU.new, memory)
  puts "#{a} over #{b} leaves #{memory[12]}, #{log.length} cycles"
  raise 'wrong' unless memory[12] == a % b
end
puts 'ok'
