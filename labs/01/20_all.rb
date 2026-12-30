require_relative '07_ripple'
require 'circt/sim/rust'
require 'tmpdir'

design = CIRCT.compile(ByteAdder, frontend: :ruby)
cases = 0
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
    256.times do |a|
      s.poke(:a, a)
      256.times do |b|
        s.poke(:b, b)
        2.times do |c|
          s.poke(:cin, c).evaluate
          whole = a + b + c
          s.expect(:sum, whole & 255).expect(:cout, whole >> 8)
          cases += 1
        end
      end
    end
  end
end
puts "#{cases} input combinations checked"
