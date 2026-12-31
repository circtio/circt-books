require_relative '../labs/09_random'
require_relative '../labs/07_table'
require_relative '../labs/12_core'

# The words of a program without any jumps, with three nops wherever
# somebody needs a result that isn't in the registers yet
def spaced(words)
  model = Model.new(nil)
  out = []
  words.each do |word|
    name, _, a, b = model.explain(word)
    shape = CHART[name][0]
    reads = {r: [a, b], s: [a, b], i: [a], shift: [a]}.fetch(shape, []) - [0]
    # Which registers do the last three write? 0 if they don't.
    late = [0, 0, 0, *out].last(3).map do |w|
      other, d = model.explain(w)
      other.nil? || %i[s b].include?(CHART[other][0]) ? 0 : d
    end
    while (reads & late).any?
      out << encode('addi', 0, 0, 0)
      late = late.drop(1) << 0
    end
    out << word
  end
  out
end

done = ticks = 0
useful = 0
names = CHART.keys.reject { |name| %w[jal jalr].include?(name) || CHART[name][0] == :b }
40.times do |seed|
  nonsense = Nonsense.new(Random.new(seed), names: names, rounds: 1)
  bytes = nonsense.bytes
  words = bytes.each_slice(4).map { |four| four.each_with_index.sum { |v, i| v << (8 * i) } }
  body = words.length - 7                  # without the loop at the end
  words = spaced(words.first(body))
  useful += body
  code = [*words, *[encode('addi', 0, 0, 0)] * 4].flat_map { |word| bytes_of(word, 4) }
  bench = Bench.new(Core, code)
  model = Model.new(Memory.new(code))
  words.length.times do
    model.step
    bench.step
    raise 'different' if bench.x != model.x

    done += 1
  end
  ticks += bench.ticks
end
puts "#{done} instructions, no difference"
puts "#{useful} of them aren't nops, #{(ticks / useful.to_f).round(2)} ticks for each"
