require_relative '03_accept'
require_relative '12_clock'

class Checksum < CIRCT::Component
  input :clk
  input :rst
  input :clear
  input :valid
  input :ready
  input :byte, width: 8
  output :total, width: 8
  output :take
  output :wrap
  wire :available
  wire :enable
  wire :load
  wire :next_data, width: 8
  wire :carry
  wire :zero
  wire :prior, width: 8
  wire :candidate, width: 8

  instance :gate, Accept
  instance :plus, H::RippleCarryAdder, width: 8
  instance :stored, H::Register, width: 8
  port :valid => [:gate, :valid]
  port :available => [:gate, :ready]
  port [:gate, :take] => :enable
  port :prior => [:plus, :a]
  port :byte => [:plus, :b]
  port :zero => [:plus, :cin]
  port [:plus, :sum] => :candidate
  port [:plus, :cout] => :carry
  port :clk => [:stored, :clk]
  port :rst => [:stored, :rst]
  port :load => [:stored, :en]
  port :next_data => [:stored, :d]
  port [:stored, :q] => :prior

  behavior do
    zero <= lit(0, width: 1)
    available <= ready & ~rst & ~clear
    load <= enable | clear
    next_data <= mux(clear, lit(0, width: 8), candidate)
    total <= prior
    take <= enable
    wrap <= enable & carry
  end
end

if $PROGRAM_NAME == __FILE__
  c = Checksum.new('acc')
  edge(c, rst: 1, clear: 0, valid: 1, ready: 1, byte: 0xff) { check(c, take: 0) }
  check(c, total: 0)
  rows = [[1, 1, 0xf8], [1, 0, 0x19], [1, 1, 0x19],
          [0, 1, 0xff], [1, 1, 0x19]]
  exact = 0
  rows.each do |v, r, data|
    take = (v == 1 && r == 1) ? 1 : 0
    before = exact % 256
    exact += data if take == 1
    edge(c, rst: 0, valid: v, ready: r, byte: data) do
      over = before + data > 255 ? take : 0
      check(c, total: before, take: take, wrap: over)
      printf "%d%d %02X %02X %d %d ", v, r, data, before, take, over
    end
    check(c, total: exact % 256)
    printf "%02X\n", c.get_output(:total)
  end
  raise 'result' unless exact == 298
  edge(c, clear: 1) { check(c, take: 0, total: 42) }
  check(c, total: 0)
end
