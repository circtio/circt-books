require_relative '18_picture'

def as_byte(n)
  n &= 255
  n > 127 ? n - 256 : n
end

# The same hops, but with the squares added up in a byte.
def hops_in_bytes(cx, cy)
  x = y = 0
  LIMIT.times do |count|
    return count if x.abs > 15 || y.abs > 15
    return count if ((x * x + y * y) & 255) > 64

    x, y = hop_in_bytes(x, y, cx, cy)
  end
  LIMIT
end

def hop_in_bytes(x, y, cx, cy)
  across = as_byte(x * x - y * y)
  up = (2 * x.abs * y.abs & 255) / 4
  up = -up if x.negative? != y.negative?
  [as_byte(quarter(across) + cx), as_byte(up + cy)]
end

if $PROGRAM_NAME == __FILE__
  late = Hash.new(0)
  letters = 0
  YS.each do |cy|
    XS.each do |cx|
      extra = hops_in_bytes(cx, cy) - hops(cx, cy)
      late[[cx, cy, extra]] += 1 if extra != 0
      letters += 1 if [hops_in_bytes(cx, cy), hops(cx, cy)].count(LIMIT) == 1
    end
  end
  late.each do |(cx, cy, extra), n|
    puts "c=(#{cx},#{cy}): #{n} letters, #{extra} hop late"
  end
  puts "#{late.values.sum} letters are late, #{letters} letters are different"
end
