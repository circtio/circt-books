require_relative '04_model'

# Who is in which stage? Gives back the text for the five columns.
def stages(bench, bytes, fetching = bench.inside(:pc))
  model = Model.new(nil)
  places = %w[d x m w].map do |stage|
    bench.inside("#{stage}_pc") if bench.inside("#{stage}_valid") == 1
  end
  [fetching, *places].map do |at|
    next '-'.ljust(12) unless at && at < bytes.length

    word = bytes[at, 4].each_with_index.sum { |v, i| v << (8 * i) }
    name, rd = model.explain(word)
    shape = CHART[name][0]
    rd = 0 if %i[s b].include?(shape)
    "#{format('%02x', at)} #{name} #{NAMES[rd] if rd != 0}".ljust(12)
  end
end

# Run for some ticks and print one line for each
def watch(bench, bytes, ticks)
  puts 'tick  ' + %w[F D X M W].map { |name| name.ljust(12) }.join.rstrip
  ticks.times do
    puts format('%4d  %s', bench.ticks, stages(bench, bytes).join.rstrip)
    if bench.look(:done) == 1 && bench.look(:done_rd) != 0
      bench.x[bench.look(:done_rd)] = bench.look(:done_value)
    end
    bench.tick
  end
end

def registers(bench, *names)
  puts names.map { |name| "#{name} = #{signed(bench.x[REGISTERS[name]])}" }.join('  ')
end
