require_relative '08_ripple'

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

if $PROGRAM_NAME == __FILE__
  ours = SharedAdd.new
  library = H::AddSub.new(width: 8)
  values = [0, 1, 0x19, 0x7f, 0x80, 0xf8, 0xff]
  values.each do |a|
    values.each do |b|
      [0, 1].each do |sub|
        drive(library, a: a, b: b, sub: sub)
        result, carry, over = read(library, :result, :cout, :overflow)
        drive(ours, a: a, b: b, sub: sub)
        check(ours, result: result, cout: carry, overflow: over)
      end
    end
  end
  puts '98 byte operations matched'
end
