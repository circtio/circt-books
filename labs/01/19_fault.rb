require_relative '18_page'

def prefixes(bytes)
  u = PageSum.new
  clear_page_control(u)
  fill(u, 0, bytes)
  edge(u, go: 1, base: 0, count: bytes.size)
  bytes.map do
    edge(u, go: 0, ready: 1)
    u.get_output(:total)
  end
end

good = prefixes([0xf8, 0x19, 0x19])
bad = prefixes([0x19, 0xf8, 0x19])
raise 'good' unless good == [248, 17, 42]
raise 'collision' unless bad == [25, 17, 42]
first = good.zip(bad).index { |a, b| a != b }
puts "total #{good.last} both runs, first divergence at transfer #{first + 1}"
