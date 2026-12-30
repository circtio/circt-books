require_relative '../../labs/02/15_helper'
require_relative 'change'

def time(program)
  list = (1..100).to_a
  board = SharedBoard.new
  board.install(fill(0 => assemble(program), 0x0300 => list).first(0x0400))
  cycles = 0
  until board.get_output(:halted) == 1
    edge(board)
    cycles += 1
  end
  raise 'wrong total' unless board.box(3) == 186
  cycles
end

[0, 10, 20, 40].each do |n|
  puts "#{n} NOPs: #{time(ASK.sub('wait:', "#{"        NOP\n" * n}wait:"))} cycles"
end
puts 'ok'
