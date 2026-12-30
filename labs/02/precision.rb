require_relative 'numeric'

def signed8(n)
  ((n + 128) % 256) - 128
end

def byte_orbit(cr, ci, cutoff: 15)
  x = y = 0
  LIMIT.times do |i|
    entry = [i, x, y]
    if x.abs > cutoff || y.abs > cutoff
      yield(*entry, nil) if block_given?
      return ['#', i]
    end
    sum = x * x + y * y
    yield(*entry, sum) if block_given?
    return ['#', i] if (sum & 255) > 64
    d = signed8(x * x - y * y)
    cross = ((2 * x.abs * y.abs) & 255) / 4
    x, y = signed8(shrink(d) + cr), signed8((x * y < 0 ? -cross : cross) + ci)
  end
  ['.', LIMIT]
end

def measured_model
  Y_GRID.map { |ci| X_GRID.map { |cr| byte_orbit(cr, ci).first }.join }
end

if $PROGRAM_NAME == __FILE__
  bad = []
  X_GRID.uniq.product(Y_GRID.uniq).each do |a, b|
    ideal = LIMIT
    orbit(a, b) { |i, x, y| ideal = i if x * x + y * y > 64 }
    actual = byte_orbit(a, b).last
    bad << [a, b, ideal, actual] if actual != ideal
  end
  p bad
  raise "domain" unless bad.size == 6 && bad.all? { |a, b, i, j| j == i + 1 }
  byte_orbit(-5, -4) { |i, x, y, s| p [i, x, y, s, s & 255] if s }
  puts measured_model.join.chars.tally
  puts "identical picture #{measured_model == expected}"
  raise "classification" unless measured_model == expected
end
