require_relative 'pins'

class Writeback < HD::Component
  include CIRCT::DSL::Behavior
  input :clk
  input :rst
  input :value, width: 8
  input :op, width: 4
  input :bypass
  input :write_a
  input :write_z
  output :a, width: 8
  output :z
  output :candidate, width: 8
  wire :calc, width: 8
  wire :alu_zero
  wire :next_z

  instance :unit, HD::ALU, width: 8
  instance :choose, HD::Mux2, width: 8
  instance :reg, HD::Register, width: 8
  instance :flag, HD::DFlipFlop
  port :clk => [[:reg, :clk], [:flag, :clk]]
  port :rst => [[:reg, :rst], [:flag, :rst]]
  port :a => [:unit, :a]
  port :value => [[:unit, :b], [:choose, :b]]
  port :op => [:unit, :op]
  port [:unit, :result] => :calc
  port [:unit, :zero] => :alu_zero
  port :calc => [:choose, :a]
  port :bypass => [:choose, :sel]
  port [:choose, :y] => :candidate
  port :candidate => [:reg, :d]
  port :write_a => [:reg, :en]
  port [:reg, :q] => :a
  port :next_z => [:flag, :d]
  port :write_z => [:flag, :en]
  port [:flag, :q] => :z

  behavior do
    next_z <= mux(bypass, value == lit(0, width: 8), alu_zero)
  end
end

if $PROGRAM_NAME == __FILE__
  w = Writeback.new('wb')
  edge(w, rst: 1)
  drive(w, rst: 0)
  vectors = [
    [253, 0, 1, 1, 1, 253, 0],
    [  3, 0, 0, 1, 1,   0, 1],
    [ 37, 0, 1, 1, 1,  37, 0],
    [ 37, 1, 0, 0, 1,  37, 1],
    [ 38, 1, 0, 0, 0,  37, 1],
    [ 38, 1, 0, 0, 1,  37, 0]
  ]
  vectors.each do |byte, op, raw, wa, wz, a, z|
    edge(w, value: byte, op: op, bypass: raw, write_a: wa, write_z: wz) do
      print "#{read(w, :candidate).first} -> "
    end
    p read(w, :a, :z)
    raise 'writeback' unless read(w, :a, :z) == [a, z]
  end
end
