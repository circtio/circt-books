require_relative '../../labs/02/21_count'

def in_bytes(cx, cy, limit)
  x = y = 0
  limit.times do |count|
    return count if x.abs > 15 || y.abs > 15 || ((x * x + y * y) & 255) > 64

    x, y = hop_in_bytes(x, y, cx, cy)
  end
  limit
end

def truly(cx, cy, limit)
  x = y = 0
  limit.times do |count|
    return count if far?(x, y)

    x, y = hop(x, y, cx, cy)
  end
  limit
end

points = YS.uniq.product(XS.uniq)
changed = (1..30).select do |limit|
  points.any? do |cy, cx|
    (in_bytes(cx, cy, limit) == limit) != (truly(cx, cy, limit) == limit)
  end
end
puts "limits below 31 that change the picture: #{changed.join(' ')}"
wide = (-16..15).to_a.product((-16..15).to_a)
fooled = wide.select do |cx, cy|
  in_bytes(cx, cy, 12) == 12 && truly(cx, cy, 12) < 12
end
puts "#{fooled.length} points from -4 to 3.75 are drawn as dots by mistake"
p fooled.first(8)
puts 'ok'
