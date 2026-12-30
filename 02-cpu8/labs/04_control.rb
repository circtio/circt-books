require_relative '../../01-digital-logic/labs/12_clock'

FETCH = 0x01
DECODE = 0x02
READ = 0x05
EXECUTE = 0x06
WRITE = 0x07
HALT = 0xff

class Controller < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :reads
  input :stores
  input :stops
  output :state, width: 8
  output :keep_ir
  output :keep_data
  output :write_a
  output :mem_read
  output :mem_write
  output :halted

  behavior do
    keep_ir <= (state == FETCH)
    keep_data <= (state == READ)
    write_a <= (state == EXECUTE) & reads
    mem_read <= (state == FETCH) | (state == READ)
    mem_write <= (state == WRITE)
    halted <= (state == HALT)
  end

  sequential clock: :clk, reset: :rst, reset_values: {state: 0} do
    state <= case_select(state, {
      FETCH => DECODE,
      DECODE => mux(stops, HALT, mux(stores, WRITE, mux(reads, READ, EXECUTE))),
      READ => EXECUTE,
      HALT => HALT
    }, default: FETCH)
  end
end

if $PROGRAM_NAME == __FILE__
  unit = Controller.new
  {'load, add, subtract' => [1, 0, 0], 'store' => [0, 1, 0],
   'stop' => [0, 0, 1], 'nothing' => [0, 0, 0]}.each do |name, wires|
    reads, stores, stops = wires
    edge(unit, rst: 1, reads: reads, stores: stores, stops: stops)
    edge(unit, rst: 0)
    states = []
    6.times do
      states << unit.get_output(:state)
      edge(unit)
      break if unit.get_output(:state) == FETCH
    end
    puts "#{name}: #{states.map { |s| s.to_s(16).upcase }.join(' ')}"
  end
end
