require_relative '16_model'
require_relative '09_random'
require_relative '10_table'
require_relative '16_core'

done = ticks = 0
60.times do |seed|
  # Every second instruction multiplies or divides.
  names = seed.even? ? PRODUCTS.keys * 5 + CHART.keys : CHART.keys
  bytes = Nonsense.new(Random.new(seed), names: names).bytes
  bench = Bench.new(Core, bytes)
  model = Model.new(Memory.new(bytes))
  done += side_by_side(bench, model)
  ticks += bench.ticks
  same_boxes(bench, model)
end
puts "#{done} instructions, no difference"
puts format('%.2f ticks for each', ticks / done.to_f)
