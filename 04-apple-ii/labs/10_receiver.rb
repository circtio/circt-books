require 'circt'

# Takes in what a keyboard sends, bit by bit, and gives us bytes.
class Receiver < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :key_clk
  input :key_data
  output :code, width: 8
  output :fresh
  wire :clk_1
  wire :clk_2
  wire :clk_3
  wire :data_1
  wire :data_2
  wire :bits, width: 11
  wire :count, width: 4
  wire :quiet, width: 12

  sequential clock: :clk, reset: :rst, reset_values: {
    clk_1: 1, clk_2: 1, clk_3: 1, data_1: 1, data_2: 1,
    bits: 0, count: 0, quiet: 0, code: 0, fresh: 0
  } do
    # Two flip-flops for each wire, and one more to see the clock fall
    clk_1 <= key_clk
    clk_2 <= clk_1
    clk_3 <= clk_2
    data_1 <= key_data
    data_2 <= data_1
    falls = clk_3 & ~clk_2

    # The new bit comes in at the top.
    all = cat(data_2, bits[10..1])
    bits <= mux(falls, all, bits)

    # If nothing has come for 4095 ticks, begin again.
    given_up = quiet == 4095
    quiet <= mux(falls, lit(0, width: 12), mux(given_up, quiet, quiet + 1))
    eleventh = falls & (count == 10)
    count <= mux(eleventh | (given_up & ~falls), lit(0, width: 4),
                 mux(falls, count + 1, count))

    # A 0 to begin with, a 1 at the end, and an odd number of ones
    odd = (1..9).map { |i| all[i] }.reduce { |a, b| a ^ b }
    good = eleventh & ~all[0] & all[10] & odd
    code <= mux(good, all[8..1], code)
    fresh <= good
  end
end
