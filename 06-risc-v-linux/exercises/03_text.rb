require_relative '../labs/04_model'

# A word becomes text. explain is from the model.
def text(word)
  name, d, a, b, n = Model.new(nil).explain(word)
  d, a, b = [d, a, b].map { |r| NAMES[r] }
  things = case CHART[name][0]
           when :r then [d, a, b]
           when :i then LOADS.key?(name) ? [d, "#{n}(#{a})"] : [d, a, n]
           when :shift then [d, a, n]
           when :s then [b, "#{n}(#{a})"]
           when :b then [a, b, n]
           when :u then [d, n >> 12]
           else [d, n]
           end
  "#{name} #{things.join(', ')}"
end

[0x00b50633, 0x00052503, 0xfe010113].each { |word| puts format('%08x  %s', word, text(word)) }

random = Random.new(3)
count = 0
20_000.times do
  shape, op, f3, f7 = CHART.values.sample(random: random)
  next unless %i[r i shift s b u j].include?(shape)

  word = SHAPES[shape].call(op, f3, f7, random.rand(32), random.rand(32), random.rand(shape == :shift ? 32 : 4096) & ~1)
  back, = assemble(text(word))
  raise text(word) if back != bytes_of(word, 4)

  count += 1
end
puts "#{count} words became text, and the text became the same words"
[0x00000000, 0xffffffff].each { |word| puts Model.new(nil).explain(word).first.inspect }
