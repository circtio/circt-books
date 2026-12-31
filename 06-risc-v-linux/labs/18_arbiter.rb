require 'circt'

# Two want the memory. One of them gets it, and keeps it until it's
# finished. If both ask at the same time, it's the one for the numbers:
# an instruction in M is older than one that's still being fetched.
class Arbiter < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :i_ask
  input :d_ask
  output :i_turn
  output :d_turn
  input :over
  wire :busy
  wire :who
  behavior do
    i_turn <= busy & ~who
    d_turn <= busy & who
  end
  sequential clock: :clk, reset: :rst, reset_values: {busy: 0, who: 0} do
    who <= mux(busy, who, d_ask)
    busy <= mux(busy, ~over, d_ask | i_ask)
  end
end
