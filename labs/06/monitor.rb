require_relative 'wire_echo'

class StoreHistory < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :pc, width: 32
  input :addr, width: 32
  input :value, width: 32
  input :write
  output :last_pc, width: 32
  output :last_byte, width: 8
  output :count, width: 16

  sequential clock: :clk, reset: :rst,
             reset_values: { last_pc: 0, last_byte: 0, count: 0 } do
    event = write & (addr == lit(UART, width: 32))
    last_pc <= mux(event, pc, last_pc)
    last_byte <= mux(event, value[7..0], last_byte)
    count <= mux(event, count + lit(1, width: 16), count)
  end
end

class ObservedCPU < CIRCT::HDL::Component
  include CIRCT::DSL::Behavior
  instance :core, RV::CPU
  instance :history, StoreHistory
  schema = RV::CPU.new('schema')
  schema.inputs.each do |name, pin|
    input name, width: pin.width
    port name => [:core, name]
  end
  schema.outputs.each do |name, pin|
    output name, width: pin.width
    port [:core, name] => name
  end
  port :clk => [:history, :clk]
  port :rst => [:history, :rst]
  port [:core, :data_we] => [:history, :write]
  port [:core, :data_addr] => [:history, :addr]
  port [:core, :data_wdata] => [:history, :value]
  port [:core, :debug_pc] => [:history, :pc]

  output :store_count, width: 16
  output :store_pc, width: 32
  output :store_byte, width: 8
  port [:history, :count] => :store_count
  port [:history, :last_pc] => :store_pc
  port [:history, :last_byte] => :store_byte
end

if __FILE__ == $PROGRAM_NAME
  wired_echo(0x7e, ObservedCPU) do |sim|
    history = %w[store_count store_pc store_byte].map { |pin| sim.peek(pin) }
    p history
    raise unless history == [1, 32, 126]
  end
end
