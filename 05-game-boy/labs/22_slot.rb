require 'circt'

# One of the ten places for the objects of a line. It keeps what it was
# given, and says so when the picture gets to its place from the left.
class Slot < CIRCT::SequentialComponent
  include CIRCT::DSL::Behavior
  include CIRCT::DSL::Sequential
  input :clk
  input :rst
  input :clear
  input :keep
  input :new_number, width: 6
  input :new_x, width: 8
  input :new_row, width: 4
  input :position, width: 8
  input :done
  output :hit
  output :number, width: 6
  output :row, width: 4
  wire :full
  wire :x, width: 8

  behavior do
    hit <= full & (x == position)
  end

  sequential clock: :clk, reset: :rst,
             reset_values: {full: 0, number: 0, x: 0, row: 0} do
    full <= mux(clear | done, lit(0, width: 1), full | keep)
    number <= mux(keep, new_number, number)
    x <= mux(keep, new_x, x)
    row <= mux(keep, new_row, row)
  end
end
