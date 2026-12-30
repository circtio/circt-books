require_relative '../../labs/01/04_pins'

class Equal < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  output :same

  behavior do
    m = local(:m, ~(a ^ b), width: 8)
    same <= m[7] & m[6] & m[5] & m[4] & m[3] & m[2] & m[1] & m[0]
  end
end

unit = Equal.new
values = [0, 1, 2, 4, 8, 16, 32, 64, 128, 255]
values.each do |a|
  values.each do |b|
    drive(unit, a: a, b: b)
    check(unit, same: a == b ? 1 : 0)
  end
end
puts 'ok'
