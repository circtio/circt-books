require_relative '../../labs/01/07_adders'

class CountOnes < CIRCT::Component
  input :x, width: 7
  output :count, width: 3
  %w[x0 x1 x2 x3 x4 x5 x6 s1 s2 c1 c2 c3 n0 n1 n2].each { |n| wire n.to_sym }

  instance :first, ColumnSum
  instance :second, ColumnSum
  instance :ones, ColumnSum
  instance :twos, ColumnSum
  port :x0 => [:first, :a]
  port :x1 => [:first, :b]
  port :x2 => [:first, :cin]
  port :x3 => [:second, :a]
  port :x4 => [:second, :b]
  port :x5 => [:second, :cin]
  port [:first, :sum] => :s1
  port [:second, :sum] => :s2
  port :s1 => [:ones, :a]
  port :s2 => [:ones, :b]
  port :x6 => [:ones, :cin]
  port [:ones, :sum] => :n0
  port [:first, :cout] => :c1
  port [:second, :cout] => :c2
  port [:ones, :cout] => :c3
  port :c1 => [:twos, :a]
  port :c2 => [:twos, :b]
  port :c3 => [:twos, :cin]
  port [:twos, :sum] => :n1
  port [:twos, :cout] => :n2

  behavior do
    x0 <= x[0]
    x1 <= x[1]
    x2 <= x[2]
    x3 <= x[3]
    x4 <= x[4]
    x5 <= x[5]
    x6 <= x[6]
    count <= cat(n2, n1, n0)
  end
end

unit = CountOnes.new
128.times do |x|
  ones = 0
  7.times { |i| ones += x[i] }
  drive(unit, x: x)
  check(unit, count: ones)
end
puts 'ok'
