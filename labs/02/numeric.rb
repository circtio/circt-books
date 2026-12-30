require_relative 'coordinates'

# Work in signed, unbounded Ruby integers. Divide towards zero.
def shrink(v)
  (v <=> 0) * (v.abs / 4)
end

def orbit(cr, ci)
  x = y = 0
  LIMIT.times do |i|
    yield i, x, y if block_given?
    return '#' if x * x + y * y > 64
    x, y = shrink(x * x - y * y) + cr, shrink(2 * x * y) + ci
  end
  '.'
end

def expected
  Y_GRID.map { |ci| X_GRID.map { |cr| orbit(cr, ci) }.join }
end

if $PROGRAM_NAME == __FILE__
  classes, max_sum = Hash.new(0), 0
  X_GRID.uniq.product(Y_GRID.uniq).each do |x, y|
    orbit(x, y) do |_, a, b|
      if a.abs > 15 || b.abs > 15
        classes[:early] += 1
      else
        max_sum = [max_sum, a * a + b * b].max
        classes[:regular] += 1
      end
    end
  end
  puts "admitted sum maximum #{max_sum} #{classes}"
  puts expected.join.chars.tally
  puts "point #{orbit(-8, -5) { |i, x, y| p [i, x, y] }}"
  puts "center #{orbit(0, 0)}"
  raise unless expected.size == 24 && expected == expected.reverse
end
