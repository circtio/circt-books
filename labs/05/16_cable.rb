require_relative '02_pins'

class Cable < CIRCT::HDL::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential

  input :clk
  input :reset
  input :one
  input :zero
  input :wr_n
  input :select_data
  input :select_ctrl
  input :a_tx, width: 8
  input :b_tx, width: 8
  output :a_rx, width: 8
  output :b_rx, width: 8
  output :a_irq
  output :b_irq
  wire :sclk
  wire :a_bit
  wire :b_bit
  wire :previous
  wire :held

  [:a, :b].each do |side|
    instance side, GB::Link
    port :clk => [side, :clk_sys]
    port :reset => [side, :rst]
    port :one => [side, :ce]
    port :one => [side, :sc_start_in]
    port :wr_n => [side, :cpu_wr_n]
    port :select_data => [side, :sel_sb]
    port :select_ctrl => [side, :sel_sc]
    port :"#{side}_tx" => [side, :sb_in]
    port [side, :sb] => :"#{side}_rx"
    port [side, :serial_irq] => :"#{side}_irq"
    port [side, :serial_data_out] => :"#{side}_bit"
  end
  port :one => [:a, :sc_int_clock_in]
  port :zero => [:b, :sc_int_clock_in]
  port [:a, :serial_clk_out] => :sclk
  port :sclk => [:b, :serial_clk_in]
  port :a_bit => [:b, :serial_data_in]
  port :held => [:a, :serial_data_in]

  sequential clock: :clk, reset: :reset,
             reset_values: { previous: 1, held: 1 } do
    previous <= sclk
    held <= mux(previous & ~sclk, b_bit, held)
  end
end

pair = wire_up(Cable, one: 1, zero: 0, wr_n: 1)
edge(pair, reset: 1)
edge(pair, reset: 0, select_data: 1, wr_n: 0, a_tx: 0xa6, b_tx: 0x59)
edge(pair, select_data: 0, select_ctrl: 1)
drive(pair, wr_n: 1, select_ctrl: 0)
requests = {}
(1..4096).each do |tick|
  edge(pair)
  irq = read(pair, :a_irq, :b_irq)
  requests[tick] = irq if irq != [0, 0]
end
raise requests.inspect unless requests == { 3585 => [0, 1], 4096 => [1, 0] }
raise "exchange" unless read(pair, :a_rx, :b_rx) == [0x59, 0xa6]
p requests
p read(pair, :a_rx, :b_rx)
