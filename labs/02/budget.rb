require_relative 'precision'

def pixel_time(cr, ci, cutoff)
  cost = 0
  char, = byte_orbit(cr, ci, cutoff: cutoff) do |_, x, y, sum|
    cost += 14                         # iteration limit
    cost += x < 0 ? 77 : 65           # x magnitude and class
    next if x.abs > cutoff
    cost += y < 0 ? 77 : 65           # y magnitude and class
    next if y.abs > cutoff
    cost += 98                         # square, add, classify
    next if (sum & 255) > 64
    diff = signed8(x * x - y * y)
    cost += diff < 0 ? 130 : 102      # real part
    cost += (x < 0) != (y < 0) ? 137 : 121
    cost += 36                         # write both, advance, jump
  end
  cost += char == '.' ? 14 + 9 : 9 + 5
  cost + 27                            # plot through write request
end

def schedule(cutoff: 15)
  writes = []
  t = 1 + 5 + 131                      # reset, jump and setup
  Y_GRID.each do |ci|
    t += 14 + 28 + 8                   # row test, lookup and init
    X_GRID.each do |cr|
      t += 14 + 28 + 16                # column test, lookup and init
      t += pixel_time(cr, ci, cutoff)
      writes << t
      t += 1 + 13 + 5                  # commit, advance low, branch
      t += 13 if writes.length % 256 == 0
      t += 13 + 5                      # advance column and jump
    end
    t += 14 + 13 + 5                   # end of line
  end
  [writes, t + 14 + 2]                 # end of frame and halt
end

if $PROGRAM_NAME == __FILE__
  writes, stop = schedule
  actual = [writes.first, writes[810], writes.last, stop]
  p actual
  raise 'budget' unless actual == [1053, 2_670_672, 6_957_063, 6_957_148]
end
