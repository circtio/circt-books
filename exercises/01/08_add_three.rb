require_relative '../../labs/01/04_pins'

class AddThree < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :c, width: 8
  output :sum, width: 10

  behavior do
    two = local(:two, a + b, width: 9)
    sum <= local(:three, two + c, width: 10)
  end
end

unit = AddThree.new
values = [0, 1, 0x11, 0x19, 0x7f, 0x80, 0xf8, 0xfe, 0xff]
values.each do |a|
  values.each do |b|
    values.each do |c|
      drive(unit, a: a, b: b, c: c)
      check(unit, sum: a + b + c)
    end
  end
end
puts 'ok'
