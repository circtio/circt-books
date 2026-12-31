require 'circt'

# The large memory. After you've asked, it takes some ticks to find the
# row. Then the words come one after another, one in each tick.
class Dram < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  FINDING = 6                    # ticks until the first word
  input :clk
  input :rst
  input :ask
  input :write
  input :at, width: 30           # which word is the first?
  input :last, width: 4          # how many come after it?
  output :beat                   # a word goes over in this tick
  output :over                   # and it's the last one
  output :chip_at, width: 30     # for the chips themselves
  output :chip_write

  wire :count, width: 5
  behavior do
    beat <= ask & (count >= FINDING)
    over <= ask & (count == cat(lit(0, width: 1), last) + FINDING)
    chip_at <= at + (count - FINDING)[3..0]
    chip_write <= beat & write
  end
  sequential clock: :clk, reset: :rst, reset_values: {count: 0} do
    count <= mux(ask & ~over, count + 1, lit(0, width: 5))
  end
end
