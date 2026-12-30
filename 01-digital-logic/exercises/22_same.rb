require_relative '08_lookahead'
require 'circt/sim/rust'
require 'tmpdir'

class Lookahead8 < CIRCT::Component
  input :a, width: 8
  input :b, width: 8
  input :cin
  output :sum, width: 8
  output :cout
  wire :middle
  %i[al ah bl bh sl sh].each { |name| wire name, width: 4 }

  instance :low, Lookahead4
  instance :high, Lookahead4
  port :al => [:low, :a]
  port :bl => [:low, :b]
  port :cin => [:low, :cin]
  port [:low, :sum] => :sl
  port [:low, :cout] => :middle
  port :ah => [:high, :a]
  port :bh => [:high, :b]
  port :middle => [:high, :cin]
  port [:high, :sum] => :sh
  port [:high, :cout] => :cout

  behavior do
    al <= a[3..0]
    ah <= a[7..4]
    bl <= b[3..0]
    bh <= b[7..4]
    sum <= cat(sh, sl)
  end
end

design = CIRCT.compile(Lookahead8, frontend: :ruby)
cases = 0
Dir.mktmpdir do |dir|
  CIRCT::Session.open(design, backend: :interpreter, cache: dir) do |s|
    256.times do |a|
      256.times do |b|
        2.times do |c|
          s.poke(:a, a).poke(:b, b).poke(:cin, c).evaluate
          s.expect(:sum, (a + b + c) % 256).expect(:cout, (a + b + c) / 256)
          cases += 1
        end
      end
    end
  end
end
puts "#{cases} sums checked"
