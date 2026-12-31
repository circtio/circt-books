require_relative '09_random'
require_relative '07_table'
require_relative '08_cpu'

count = 0
used = Hash.new(0)
60.times do |seed|
  bytes = Nonsense.new(Random.new(seed)).bytes
  bench = Bench.new(Cpu, bytes)
  model = Model.new(Memory.new(bytes))
  count += side_by_side(bench, model)
  same_boxes(bench, model)
  bytes.each_slice(4) do |b|
    name, = model.explain(b.each_with_index.sum { |v, i| v << (8 * i) })
    used[name] += 1
  end
end
puts "#{count} instructions, no difference"
puts "#{used.length} kinds, the rarest: #{used.min_by(&:last).join(' ')} times"
