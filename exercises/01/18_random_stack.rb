require_relative '../../labs/01/18_stack'

unit = ByteStack.new
edge(unit, rst: 1, push: 0, pop: 0, byte: 0)
drive(unit, rst: 0)
model = []
1000.times do
  byte = rand(256)
  if rand(2) == 1
    room = model.size < 7
    edge(unit, push: 1, pop: 0, byte: byte) { check(unit, put: room ? 1 : 0) }
    model << byte if room
  elsif model.size > 0
    want = model.pop
    edge(unit, push: 0, pop: 1) { check(unit, got: 1, top: want) }
  else
    edge(unit, push: 0, pop: 1) { check(unit, got: 0) }
  end
  check(unit, sp: 7 - model.size)
end
puts '1000 random steps'
