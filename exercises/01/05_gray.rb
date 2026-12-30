require_relative '../../labs/01/04_pins'

class Gray < CIRCT::Component
  input :n, width: 4
  output :g, width: 4

  behavior do
    g <= cat(n[3], n[3..1] ^ n[2..0])
  end
end

unit = Gray.new
last = 0b1000
16.times do |n|
  drive(unit, n: n)
  code = unit.get_output(:g)
  puts "#{n} #{code}"
  changed = code ^ last
  ones = changed[0] + changed[1] + changed[2] + changed[3]
  raise 'more than one bit changed' unless ones == 1
  last = code
end
