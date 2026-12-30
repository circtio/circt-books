FRAME = 0x0800
COLS = 80
ROWS = 24
LIMIT = 12
X_GRID = COLS.times.map { |x| (-8 + Rational(12 * x, COLS - 1)).round }
Y_GRID = ROWS.times.map { |y| Rational(24 * (2 * y - 23), 5 * 23).round }
CLASSES = 256.times.map { |n| n < 16 ? 2 : n <= 64 ? 1 : 0 }

def canvas
  data = Array.new(FRAME, 0)
  data[0, 3] = [0xf9, 4, 0]
  data[0x100, CLASSES.size] = CLASSES
  data[0x200, COLS] = X_GRID.map { |x| x & 255 }
  data[0x300, ROWS] = Y_GRID.map { |y| y & 255 }
  data
end

def published
  File.binread('examples/8bit/software/bin/mandelbrot_80x24.bin').bytes
end

if $PROGRAM_NAME == __FILE__
  raise 'prefix' unless canvas.first(1024) == published.first(1024)
  puts "x counts #{X_GRID.tally.values.join(' ')}"
  puts "y counts #{Y_GRID.tally.values.join(' ')}"
  puts "classes #{CLASSES.tally}"
end
