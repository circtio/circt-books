require_relative '18_picture'

def letter_cost(cx, cy, largest)
  cost = 0
  hops(cx, cy) do |count, x, y|
    cost += 14                          # have we done twelve?
    cost += x < 0 ? 77 : 65             # the size of x, and its class
    return cost + 14 + 27 if x.abs > largest

    cost += y < 0 ? 77 : 65             # the same for y
    return cost + 14 + 27 if y.abs > largest

    cost += 98                          # squares, their sum, its class
    return cost + 14 + 27 if far?(x, y)

    cost += x * x < y * y ? 130 : 102   # the new x
    cost += (x < 0) != (y < 0) ? 137 : 121   # the new y
    cost += 36                          # put them in place, count, go back
  end
  cost + 14 + 9 + 27
end

# When each letter should be written, and when the machine should stop.
def timetable(largest: 15)
  times = []
  t = 1 + 5 + 131
  YS.each do |cy|
    t += 14 + 28 + 8
    XS.each do |cx|
      t += 14 + 28 + 16 + letter_cost(cx, cy, largest)
      times << t
      t += 1 + 13 + 5
      t += 13 if times.length % 256 == 0
      t += 13 + 5
    end
    t += 14 + 13 + 5
  end
  [times, t + 14 + 2]
end

if $PROGRAM_NAME == __FILE__
  times, stop = timetable
  puts "first letter #{times.first}, last #{times.last}, stop #{stop}"
end
