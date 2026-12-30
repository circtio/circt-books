UNIT = 16

def part(n)
  n.negative? ? -(-n / UNIT) : n / UNIT
end

x = 0
path = [0]
5.times do
  x = part(x * x) + UNIT / 2
  path << x
end
puts "in sixteenths #{path.join(' ')}, so x = #{x / UNIT.to_f}"
raise 'inside?' unless x * x > 4 * UNIT * UNIT
puts 'ok'
