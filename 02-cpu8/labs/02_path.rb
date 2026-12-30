require_relative '../../01-digital-logic/labs/12_clock'

class Path < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :data, width: 8
  input :job, width: 4
  input :loads
  input :write_a
  output :acc, width: 8
  output :z
  wire :sum, width: 8
  wire :result, width: 8

  instance :alu, H::ALU
  port :acc => [:alu, :a]
  port :data => [:alu, :b]
  port :job => [:alu, :op]
  port [:alu, :result] => :sum

  behavior do
    result <= mux(loads, data, sum)
  end

  sequential clock: :clk, reset: :rst, reset_values: {acc: 0, z: 0} do
    acc <= mux(write_a, result, acc)
    z <= mux(write_a, result == lit(0, width: 8), z)
  end
end

if $PROGRAM_NAME == __FILE__
  path = Path.new
  edge(path, rst: 1, data: 0, job: 0, loads: 0, write_a: 0)
  drive(path, rst: 0)
  [
    [0xf8, 0, 1, 1, 0xf8, 0],
    [0x19, 0, 0, 1, 0x11, 0],
    [0x19, 0, 0, 0, 0x11, 0],
    [0x11, 1, 0, 1, 0x00, 1],
    [0x05, 0, 1, 0, 0x00, 1],
    [0x05, 0, 1, 1, 0x05, 0],
    [0x00, 0, 1, 1, 0x00, 1]
  ].each do |data, job, loads, write_a, acc, z|
    edge(path, data: data, job: job, loads: loads, write_a: write_a)
    printf "%02X %d %d %d -> %02X %d\n",
           data, job, loads, write_a, *read(path, :acc, :z)
    check(path, acc: acc, z: z)
  end
end
