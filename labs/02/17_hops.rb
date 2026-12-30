# Hops on squared paper. Every number is counted in quarters.
LIMIT = 12

def quarter(n)
  n.negative? ? -(-n / 4) : n / 4
end

def hop(x, y, cx, cy)
  [quarter(x * x - y * y) + cx, quarter(2 * x * y) + cy]
end

def far?(x, y)
  x * x + y * y > 64
end

# The number of hops made before leaving the circle, or 12 if it never does.
def hops(cx, cy)
  x = y = 0
  LIMIT.times do |count|
    yield count, x, y if block_given?
    return count if far?(x, y)

    x, y = hop(x, y, cx, cy)
  end
  LIMIT
end

if $PROGRAM_NAME == __FILE__
  [[-5, -4], [1, 1], [-8, 0], [2, 0]].each do |cx, cy|
    path = []
    count = hops(cx, cy) { |_, x, y| path << "(#{x},#{y})" }
    puts "c=(#{cx},#{cy}): #{count} hops  #{path.first(6).join(' ')}"
  end
end
