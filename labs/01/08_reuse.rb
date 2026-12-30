require_relative '07_ripple'

class SharedAdd < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :sub
  output :result, width: 8
  output :cout
  output :overflow
  wire :rhs, width: 8
  wire :carry
  wire :steps, width: 8

  instance :chain, ByteAdder
  port :a => [:chain, :a]
  port :rhs => [:chain, :b]
  port :sub => [:chain, :cin]
  port [:chain, :sum] => :result
  port [:chain, :cout] => :carry
  port [:chain, :carries] => :steps

  behavior do
    rhs <= b ^ sub.replicate(8)
    cout <= carry ^ sub
    overflow <= steps[7] ^ steps[6]
  end
end

own = SharedAdd.new
lib = H::AddSub.new(width: 8)
values = [0, 1, 0x19, 0x7f, 0x80, 0xf8, 0xff]
values.product(values, [0, 1]).each do |a, b, sub|
  drive(lib, a: a, b: b, sub: sub)
  drive(own, a: a, b: b, sub: sub)
  names = %i[result cout overflow]
  check(own, **names.zip(read(lib, *names)).to_h)
end
puts '98 byte operations matched'
