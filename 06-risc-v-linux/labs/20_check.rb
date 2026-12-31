require_relative '20_model'
require_relative '09_random'
require_relative '18_desk'
require_relative '20_board'

# The program is longer than the cache for the instructions, and its
# numbers are in 24 pages that all want the same few lines.
done = ticks = 0
12.times do |seed|
  bytes = Nonsense.new(Random.new(seed), length: 2500, spread: 24,
                       names: CHART.keys - PRODUCTS.keys).bytes(tidy: true)
  desk = Desk.new(Board, bytes)
  model = Model.new(Memory.new(bytes))
  done += side_by_side(desk, model, limit: 20_000)
  same_boxes(desk, model, spread: 24)
  ticks += desk.ticks
end
puts "#{done} instructions, no difference"
puts format('%.2f ticks for each', ticks / done.to_f)
